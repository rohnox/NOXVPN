import 'package:sqflite/sqflite.dart';

/// Local SQLite database with explicit, versioned migrations.
///
/// Rules:
///  * never edit a migration that already shipped — add a new one;
///  * secrets (subscription URLs, server configs with UUIDs/passwords) are stored only
///    ENCRYPTED (ConfigCipher, key in the Android Keystore) or as a SecretStore reference;
///  * multi-row changes go through [Database.transaction] so they are atomic.
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const fileName = 'app.db';

  /// Migration N upgrades the schema from version N-1 to N.
  static final List<Future<void> Function(Transaction tx)> migrations = [_v1, _v2, _v3, _v4, _v5, _v6];

  static int get schemaVersion => migrations.length;

  /// Opens (and migrates) the database at [path]. Pass a [factory] in tests.
  static Future<AppDatabase> open(String path, {DatabaseFactory? factory}) async {
    final f = factory ?? databaseFactory;
    final db = await f.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        // Every in-memory open must be a NEW empty database (tests); files stay single-instance.
        singleInstance: path != inMemoryDatabasePath,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) => _migrate(db, 0, version),
        onUpgrade: _migrate,
        onDowngrade: (db, from, to) =>
            throw StateError('Database schema $from is newer than this app ($to). Install the newer app version.'),
      ),
    );
    return AppDatabase._(db);
  }

  static Future<void> _migrate(Database db, int from, int to) async {
    await db.transaction((tx) async {
      for (var v = from; v < to; v++) {
        await migrations[v](tx);
      }
    });
  }

  Future<void> close() => db.close();

  // ── v6: failover per subscription + the panel's info entries (user code, quota...) ──
  static Future<void> _v6(Transaction tx) async {
    await tx.execute('ALTER TABLE subscriptions ADD COLUMN failover INTEGER NOT NULL DEFAULT 1');
    await tx.execute('ALTER TABLE subscriptions ADD COLUMN info_json TEXT');
  }

  // ── v5: link of the panel's announcement (`announce-url` header) ─────────
  static Future<void> _v5(Transaction tx) async {
    await tx.execute('ALTER TABLE subscriptions ADD COLUMN announce_url TEXT');
  }

  // ── v4: the user's own name for a subscription (wins over the panel's title) ─
  static Future<void> _v4(Transaction tx) async {
    await tx.execute('ALTER TABLE subscriptions ADD COLUMN user_name TEXT');
  }

  // ── v3: automatic update per subscription + the panel's announcement ─────
  static Future<void> _v3(Transaction tx) async {
    for (final col in [
      'auto_update INTEGER NOT NULL DEFAULT 1',
      'user_hours INTEGER', // the user's own interval; null = the panel's
      'announce TEXT', // the panel's "announce" header, as sent
    ]) {
      await tx.execute('ALTER TABLE subscriptions ADD COLUMN $col');
    }
  }

  // ── v2: subscriptions + servers (phase 2) ─────────────────────────────────
  static Future<void> _v2(Transaction tx) async {
    for (final col in [
      'url_enc TEXT', // encrypted subscription URL
      'title TEXT',
      'update_hours INTEGER',
      'support_url TEXT',
      'web_url TEXT',
      'last_error TEXT',
      'last_success_at INTEGER',
      'skipped INTEGER NOT NULL DEFAULT 0',
    ]) {
      await tx.execute('ALTER TABLE subscriptions ADD COLUMN $col');
    }
    for (final col in [
      'config_enc TEXT', // encrypted share link / outbound JSON
      'dedup_key_hash TEXT',
      'last_tcp_ms INTEGER', // -1 = no answer
      'last_delay_ms INTEGER', // -1 = no answer
      'last_test_at INTEGER',
    ]) {
      await tx.execute('ALTER TABLE servers ADD COLUMN $col');
    }
    await tx.execute('''
      CREATE TABLE subscription_updates (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        subscription_id INTEGER NOT NULL REFERENCES subscriptions(id) ON DELETE CASCADE,
        at              INTEGER NOT NULL,
        ok              INTEGER NOT NULL,
        servers         INTEGER,
        error           TEXT
      )''');
    await tx.execute('CREATE INDEX idx_updates_sub ON subscription_updates(subscription_id, at)');
  }

  // ── v1: initial schema ────────────────────────────────────────────────────
  static Future<void> _v1(Transaction tx) async {
    await tx.execute('''
      CREATE TABLE settings (
        key        TEXT PRIMARY KEY,
        value      TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      )''');
    await tx.execute('''
      CREATE TABLE subscriptions (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        name            TEXT NOT NULL,
        secret_ref      TEXT NOT NULL,          -- key of the URL in SecretStore
        source          TEXT NOT NULL,          -- link | store | openvpn_login | manual
        created_at      INTEGER NOT NULL,
        updated_at      INTEGER NOT NULL,
        last_refresh_at INTEGER,
        upload_bytes    INTEGER,
        download_bytes  INTEGER,
        total_bytes     INTEGER,
        expire_at       INTEGER
      )''');
    await tx.execute('''
      CREATE TABLE servers (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        subscription_id INTEGER REFERENCES subscriptions(id) ON DELETE CASCADE,
        name            TEXT NOT NULL,
        protocol        TEXT NOT NULL,
        host_hint       TEXT,                   -- redacted host for display only
        secret_ref      TEXT NOT NULL,          -- full config lives in SecretStore
        favorite        INTEGER NOT NULL DEFAULT 0,
        sort_order      INTEGER NOT NULL DEFAULT 0,
        created_at      INTEGER NOT NULL
      )''');
    await tx.execute('CREATE INDEX idx_servers_sub ON servers(subscription_id)');
    await tx.execute('''
      CREATE TABLE routing_rules (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        kind     TEXT NOT NULL,                 -- domain | ip | geosite | geoip | app
        value    TEXT NOT NULL,
        action   TEXT NOT NULL,                 -- proxy | direct | block
        priority INTEGER NOT NULL DEFAULT 0,
        enabled  INTEGER NOT NULL DEFAULT 1
      )''');
    await tx.execute('''
      CREATE TABLE sessions (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        server_id   INTEGER REFERENCES servers(id) ON DELETE SET NULL,
        started_at  INTEGER NOT NULL,
        ended_at    INTEGER,
        bytes_up    INTEGER NOT NULL DEFAULT 0,
        bytes_down  INTEGER NOT NULL DEFAULT 0,
        end_reason  TEXT
      )''');
    await tx.execute('''
      CREATE TABLE traffic_daily (
        day        TEXT NOT NULL,               -- yyyy-MM-dd in the device time zone
        server_id  INTEGER NOT NULL DEFAULT 0,
        bytes_up   INTEGER NOT NULL DEFAULT 0,
        bytes_down INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (day, server_id)
      )''');
  }
}
