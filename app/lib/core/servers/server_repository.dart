import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../profiles/vpn_file.dart';
import '../security/config_cipher.dart';
import 'share_link.dart';
import 'subscription.dart';

class SubscriptionRow {
  const SubscriptionRow({
    required this.id,
    required this.name,
    required this.usage,
    required this.serverCount,
    this.lastSuccessAt,
    this.lastError,
    this.lastAttemptAt,
    this.updateHours,
    this.supportUrl,
    this.skipped = 0,
    this.autoUpdate = true,
    this.userHours,
    this.announce,
    this.announceUrl,
    this.failover = true,
    this.infoEntries = const [],
    this.customName,
    this.panelName = '',
  });

  final int id;

  /// What is shown: the user's own name, else the panel's title, else the link's host.
  final String name;

  /// The user's own name (null = none, the panel's is used).
  final String? customName;

  /// The name without the user's: the panel's title or the link's host (hint in the edit page).
  final String panelName;
  final SubscriptionUsage usage;
  final int serverCount;
  final DateTime? lastSuccessAt;
  final String? lastError;

  /// When the last download was tried (success or not).
  final DateTime? lastAttemptAt;

  /// The panel refused this device (device limit reached); the old servers are kept.
  bool get deviceLimit => lastError == 'device_limit';

  /// The panel's interval (`profile-update-interval`).
  final int? updateHours;
  final String? supportUrl;
  final int skipped;

  /// Automatic update on/off and the user's own interval (null = the panel's).
  final bool autoUpdate;
  final int? userHours;

  /// The panel's announcement, shown above the servers and on the home card.
  final String? announce;

  /// Link of the announcement (`announce-url`), http(s) only.
  final String? announceUrl;

  /// Automatic connection: when the chosen server does not answer, try the other servers of this
  /// subscription one by one (see the failover settings).
  final bool failover;

  /// Texts of the panel's information entries (user code, quota, expiry). Not servers.
  final List<String> infoEntries;

  /// Interval actually used: the user's, else the panel's, else 12 hours.
  int get effectiveHours => (userHours ?? updateHours ?? 12).clamp(1, 168);

  /// When the next automatic update is due (null = auto update off / never updated).
  DateTime? get nextUpdateAt =>
      !autoUpdate || lastSuccessAt == null ? null : lastSuccessAt!.add(Duration(hours: effectiveHours));
}

class ServerRow {
  const ServerRow({
    required this.id,
    required this.name,
    required this.protocol,
    required this.label,
    required this.hostHint,
    this.subscriptionId,
    this.favorite = false,
    this.lastTcpMs,
    this.lastDelayMs,
    this.lastTestAt,
  });

  final int id;
  final int? subscriptionId;
  final String name;
  final String protocol;
  final String label;
  final String hostHint;
  final bool favorite;

  /// -1 = no answer, null = not tested yet.
  final int? lastTcpMs, lastDelayMs;
  final DateTime? lastTestAt;
}

class UpdateHistoryRow {
  const UpdateHistoryRow(this.at, this.ok, this.servers, this.error);

  final DateTime at;
  final bool ok;
  final int? servers;
  final String? error;
}

/// Result of a refresh; on failure the previous servers are untouched.
class RefreshResult {
  const RefreshResult.ok(this.servers, this.skipped) : error = null;
  const RefreshResult.failed(this.error) : servers = 0, skipped = 0;

  final int servers;
  final int skipped;
  final SubscriptionFetchException? error;
  bool get ok => error == null;
}

/// Turns what is stored back into a [ServerSpec] (share link or sing-box outbound JSON).
ServerSpec specFromStored(String stored) {
  if (VpnFile.isStored(stored)) return VpnFile.decode(stored).toSpec();
  if (stored.trimLeft().startsWith('{')) {
    final spec = decodeSubscription('{"outbounds":[$stored]}').servers;
    if (spec.isEmpty) throw const ShareLinkException('bad_link');
    return spec.first;
  }
  return parseShareLink(stored);
}

class ServerRepository {
  ServerRepository(this._db, this._cipher, this._fetcher);

  final AppDatabase _db;
  final ConfigCipher _cipher;
  final SubscriptionFetcher _fetcher;

  Database get _d => _db.db;

  static Future<String> _hash(String s) async =>
      base64.encode((await Sha256().hash(utf8.encode(s))).bytes).substring(0, 22);

  // ── reading ────────────────────────────────────────────────────────────────

  Future<List<SubscriptionRow>> subscriptions() async {
    final rows = await _d.rawQuery('''
      SELECT s.*, (SELECT COUNT(*) FROM servers v WHERE v.subscription_id = s.id) AS n
      FROM subscriptions s ORDER BY s.id''');
    String? text(Object? v) {
      final s = (v as String?)?.trim();
      return s == null || s.isEmpty ? null : s;
    }

    return [
      for (final r in rows)
        SubscriptionRow(
          id: r['id']! as int,
          name: text(r['user_name']) ?? text(r['title']) ?? r['name']! as String,
          customName: text(r['user_name']),
          panelName: text(r['title']) ?? r['name']! as String,
          usage: SubscriptionUsage(
            upload: r['upload_bytes'] as int?,
            download: r['download_bytes'] as int?,
            total: r['total_bytes'] as int?,
            expire: r['expire_at'] == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(r['expire_at']! as int, isUtc: true),
          ),
          serverCount: r['n']! as int,
          lastSuccessAt: r['last_success_at'] == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(r['last_success_at']! as int),
          lastError: r['last_error'] as String?,
          lastAttemptAt: r['updated_at'] == null ? null : DateTime.fromMillisecondsSinceEpoch(r['updated_at']! as int),
          updateHours: r['update_hours'] as int?,
          supportUrl: r['support_url'] as String?,
          skipped: r['skipped'] as int? ?? 0,
          autoUpdate: (r['auto_update'] as int? ?? 1) == 1,
          userHours: r['user_hours'] as int?,
          announce: r['announce'] as String?,
          announceUrl: r['announce_url'] as String?,
          failover: (r['failover'] as int? ?? 1) == 1,
          infoEntries: _decodeInfo(r['info_json'] as String?),
        ),
    ];
  }

  /// [manual]: added one by one (links), without the WireGuard / OpenVPN profiles.
  /// [profiles]: the WireGuard / OpenVPN profiles (own tab).
  Future<List<ServerRow>> servers({int? subscriptionId, bool manual = false, bool profiles = false}) async {
    final inList = profileProtocols.map((p) => "'$p'").join(',');
    final rows = await _d.query(
      'servers',
      where: profiles
          ? 'subscription_id IS NULL AND protocol IN ($inList)'
          : manual
          ? 'subscription_id IS NULL AND protocol NOT IN ($inList)'
          : (subscriptionId == null ? null : 'subscription_id = ?'),
      whereArgs: subscriptionId == null || manual || profiles ? null : [subscriptionId],
      orderBy: profiles ? 'sort_order, id' : 'favorite DESC, sort_order, id',
    );
    return rows.map(_serverRow).toList();
  }

  ServerRow _serverRow(Map<String, Object?> r) => ServerRow(
    id: r['id']! as int,
    subscriptionId: r['subscription_id'] as int?,
    name: r['name']! as String,
    protocol: r['protocol']! as String,
    label: (r['secret_ref'] as String?) ?? r['protocol']! as String, // secret_ref holds the display label since v2
    hostHint: r['host_hint'] as String? ?? '',
    favorite: (r['favorite'] as int? ?? 0) == 1,
    lastTcpMs: r['last_tcp_ms'] as int?,
    lastDelayMs: r['last_delay_ms'] as int?,
    lastTestAt: r['last_test_at'] == null ? null : DateTime.fromMillisecondsSinceEpoch(r['last_test_at']! as int),
  );

  Future<ServerSpec> spec(int id) async => specFromStored(await stored(id));

  /// What is stored for a server, decrypted (share link, outbound JSON or profile file).
  Future<String> stored(int id) async {
    final r = await _d.query('servers', columns: ['config_enc'], where: 'id = ?', whereArgs: [id]);
    if (r.isEmpty || r.first['config_enc'] == null) throw StateError('server $id not found');
    return _cipher.decrypt(r.first['config_enc']! as String);
  }

  /// A WireGuard / OpenVPN profile as imported (with its name and login).
  Future<VpnFile?> profileFile(int id) async {
    final s = await stored(id);
    return VpnFile.isStored(s) ? VpnFile.decode(s) : null;
  }

  /// The subscription link (decrypted), e.g. to renew it in the shop.
  Future<String?> subscriptionUrl(int id) async {
    final r = await _d.query('subscriptions', columns: ['url_enc'], where: 'id = ?', whereArgs: [id]);
    final enc = r.firstOrNull?['url_enc'] as String?;
    return enc == null ? null : _cipher.decrypt(enc);
  }

  /// Everything needed to rebuild the server list elsewhere (for an encrypted backup):
  /// the manual servers as stored (share link or outbound JSON) and the subscription links.
  Future<({List<String> manual, List<({String url, bool autoUpdate, int? userHours})> subscriptions})>
  exportAll() async {
    final manual = [
      for (final r in await _d.query(
        'servers',
        columns: ['config_enc'],
        where: 'subscription_id IS NULL',
        orderBy: 'favorite DESC, sort_order, id',
      ))
        await _cipher.decrypt(r['config_enc']! as String),
    ];
    final subs = [
      for (final r in await _d.query('subscriptions', columns: ['url_enc', 'auto_update', 'user_hours'], orderBy: 'id'))
        (
          url: await _cipher.decrypt(r['url_enc']! as String),
          autoUpdate: (r['auto_update'] as int? ?? 1) == 1,
          userHours: r['user_hours'] as int?,
        ),
    ];
    return (manual: manual, subscriptions: subs);
  }

  /// Canonical form of a subscription URL for duplicate detection (case-insensitive scheme/host,
  /// no fragment, no trailing slash differences).
  static String normalizeSubscriptionUrl(String raw) {
    final trimmed = raw.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.host.isEmpty) return trimmed;
    var path = uri.path;
    while (path.length > 1 && path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }
    final normalized = uri.removeFragment().replace(
      scheme: uri.scheme.toLowerCase(),
      host: uri.host.toLowerCase(),
      path: path == '/' ? '' : path,
    );
    return normalized.toString();
  }

  /// Id of the subscription with this link, if it is already added.
  Future<int?> findSubscription(String url) async {
    final want = normalizeSubscriptionUrl(url);
    for (final r in await _d.query('subscriptions', columns: ['id', 'url_enc'])) {
      final stored = await _cipher.decrypt(r['url_enc']! as String);
      if (normalizeSubscriptionUrl(stored) == want) return r['id']! as int;
    }
    return null;
  }

  /// The stored (encrypted) value, for tests that check nothing is kept in plain text.
  Future<String?> debugRawConfig(int id) async =>
      (await _d.query('servers', columns: ['config_enc'], where: 'id = ?', whereArgs: [id])).firstOrNull?['config_enc']
          as String?;

  Future<List<UpdateHistoryRow>> history(int subscriptionId, {int limit = 20}) async {
    final rows = await _d.query(
      'subscription_updates',
      where: 'subscription_id = ?',
      whereArgs: [subscriptionId],
      orderBy: 'at DESC',
      limit: limit,
    );
    return [
      for (final r in rows)
        UpdateHistoryRow(
          DateTime.fromMillisecondsSinceEpoch(r['at']! as int),
          r['ok'] == 1,
          r['servers'] as int?,
          r['error'] as String?,
        ),
    ];
  }

  // ── writing ────────────────────────────────────────────────────────────────

  Future<Map<String, Object?>> _serverValues(ServerSpec s, int? subId, int order, int now) async => {
    'subscription_id': subId,
    'name': s.name,
    'protocol': s.protocol,
    'host_hint': s.hostHint,
    'secret_ref': s.protocolLabel,
    'config_enc': await _cipher.encrypt(s.link.isNotEmpty ? s.link : jsonEncode(s.outbound)),
    'dedup_key_hash': await _hash(s.dedupKey),
    'sort_order': order,
    'created_at': now,
  };

  /// Adds one manual server (link pasted / scanned / opened). Returns its id (existing id if duplicate).
  Future<int> addManual(ServerSpec s) async {
    final hash = await _hash(s.dedupKey);
    final dup = await _d.query(
      'servers',
      columns: ['id'],
      where: 'subscription_id IS NULL AND dedup_key_hash = ?',
      whereArgs: [hash],
    );
    if (dup.isNotEmpty) return dup.first['id']! as int;
    final now = DateTime.now().millisecondsSinceEpoch;
    return _d.insert('servers', await _serverValues(s, null, 0, now));
  }

  /// Downloads the subscription first; nothing is stored if it fails or already exists (throws).
  Future<int> addSubscription(String url) async {
    final clean = url.trim();
    if (await findSubscription(clean) != null) throw const SubscriptionFetchException('duplicate');
    final fetched = await _fetcher.fetch(clean);
    final now = DateTime.now().millisecondsSinceEpoch;
    final uri = Uri.parse(clean);
    final values = <String, Object?>{
      'name': uri.host,
      'secret_ref': '',
      'source': 'link',
      'created_at': now,
      'updated_at': now,
      'url_enc': await _cipher.encrypt(clean),
    };
    final serverValues = [
      for (var i = 0; i < fetched.decoded.servers.length; i++)
        await _serverValues(fetched.decoded.servers[i], null, i, now),
    ];
    return _d.transaction((tx) async {
      final id = await tx.insert('subscriptions', values);
      await _applyFetch(tx, id, fetched, serverValues, now);
      return id;
    });
  }

  /// Re-downloads a subscription. On failure the old server list stays and the error is recorded.
  Future<RefreshResult> refresh(int id) async {
    final r = await _d.query('subscriptions', columns: ['url_enc'], where: 'id = ?', whereArgs: [id]);
    if (r.isEmpty) throw StateError('subscription $id not found');
    final url = await _cipher.decrypt(r.first['url_enc']! as String);
    final now = DateTime.now().millisecondsSinceEpoch;
    try {
      final fetched = await _fetcher.fetch(url);
      final serverValues = [
        for (var i = 0; i < fetched.decoded.servers.length; i++)
          await _serverValues(fetched.decoded.servers[i], id, i, now),
      ];
      await _d.transaction((tx) async => _applyFetch(tx, id, fetched, serverValues, now));
      return RefreshResult.ok(fetched.decoded.servers.length, fetched.decoded.skipped.length);
    } on SubscriptionFetchException catch (e) {
      await _d.transaction((tx) async {
        await tx.update('subscriptions', {'last_error': e.code, 'updated_at': now}, where: 'id = ?', whereArgs: [id]);
        await tx.insert('subscription_updates', {
          'subscription_id': id,
          'at': now,
          'ok': 0,
          'error': e.detail == null ? e.code : '${e.code}: ${e.detail}',
        });
      });
      return RefreshResult.failed(e);
    }
  }

  Future<void> _applyFetch(
    Transaction tx,
    int id,
    FetchedSubscription f,
    List<Map<String, Object?>> serverValues,
    int now,
  ) async {
    final u = f.usage;
    await tx.update(
      'subscriptions',
      {
        'title': f.title,
        'update_hours': f.updateHours,
        'support_url': f.supportUrl,
        'web_url': f.webPageUrl,
        'upload_bytes': u?.upload,
        'download_bytes': u?.download,
        'total_bytes': u?.total,
        'expire_at': u?.expire?.millisecondsSinceEpoch,
        'last_error': null,
        'last_success_at': now,
        'last_refresh_at': now,
        'updated_at': now,
        'skipped': f.decoded.skipped.length,
        'announce': f.announce, // null clears an announcement the panel took back
        'announce_url': f.announceUrl,
        'info_json': f.decoded.infos.isEmpty ? null : jsonEncode([for (final i in f.decoded.infos) i.text]),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    // The same server (same dedup key) keeps its row: id, favorite, last test results and the
    // user's selection survive an update. New servers are added, vanished ones removed.
    final existing = <String?, int>{
      for (final r in await tx.query(
        'servers',
        columns: ['id', 'dedup_key_hash'],
        where: 'subscription_id = ?',
        whereArgs: [id],
      ))
        r['dedup_key_hash'] as String?: r['id']! as int,
    };
    final kept = <int>{};
    for (final v in serverValues) {
      v['subscription_id'] = id;
      final old = existing[v['dedup_key_hash']];
      if (old != null && !kept.contains(old)) {
        kept.add(old);
        await tx.update('servers', Map.of(v)..remove('created_at'), where: 'id = ?', whereArgs: [old]);
      } else {
        await tx.insert('servers', v);
      }
    }
    for (final old in existing.values.where((i) => !kept.contains(i))) {
      await tx.delete('servers', where: 'id = ?', whereArgs: [old]);
    }
    await tx.insert('subscription_updates', {
      'subscription_id': id,
      'at': now,
      'ok': 1,
      'servers': serverValues.length,
    });
  }

  /// Automatic update on/off and the user's own interval in hours (null = the panel's).
  Future<void> setAutoUpdate(int subscriptionId, {required bool enabled, int? hours}) => _d.update(
    'subscriptions',
    {'auto_update': enabled ? 1 : 0, 'user_hours': hours},
    where: 'id = ?',
    whereArgs: [subscriptionId],
  );

  Future<void> setFailover(int subscriptionId, {required bool enabled}) =>
      _d.update('subscriptions', {'failover': enabled ? 1 : 0}, where: 'id = ?', whereArgs: [subscriptionId]);

  Future<void> setFavorite(int serverId, bool favorite) =>
      _d.update('servers', {'favorite': favorite ? 1 : 0}, where: 'id = ?', whereArgs: [serverId]);

  Future<void> recordTest(int serverId, {int? tcpMs, int? delayMs, bool clearDelay = false}) => _d.update(
    'servers',
    {
      'last_tcp_ms': ?tcpMs,
      if (clearDelay) 'last_delay_ms': null else 'last_delay_ms': ?delayMs,
      'last_test_at': DateTime.now().millisecondsSinceEpoch,
    },
    where: 'id = ?',
    whereArgs: [serverId],
  );

  /// Resets stored TCP and real-delay ping measurements for [serverIds] to null so a fresh
  /// batch test starts clean with zero stale latency values left on screen.
  Future<void> clearTests(List<int> serverIds) async {
    if (serverIds.isEmpty) return;
    final b = _d.batch();
    for (final id in serverIds) {
      b.update(
        'servers',
        {'last_tcp_ms': null, 'last_delay_ms': null, 'last_test_at': null},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
    await b.commit(noResult: true);
  }

  Future<void> deleteServer(int id) => _d.delete('servers', where: 'id = ?', whereArgs: [id]);

  /// The user's own name for a subscription; null or empty = the panel's again.
  Future<void> renameSubscription(int id, String? name) => _d.update(
    'subscriptions',
    {'user_name': (name ?? '').trim().isEmpty ? null : name!.trim()},
    where: 'id = ?',
    whereArgs: [id],
  );

  /// Replaces a subscription's link. The new link is downloaded first: if that fails nothing
  /// changes (throws [SubscriptionFetchException]); if it works, the new list replaces the old
  /// one (servers that stay the same keep their id, favorite and test results).
  Future<RefreshResult> changeSubscriptionUrl(int id, String url) async {
    final clean = url.trim();
    final other = await findSubscription(clean);
    if (other != null && other != id) throw const SubscriptionFetchException('duplicate');
    final fetched = await _fetcher.fetch(clean);
    final now = DateTime.now().millisecondsSinceEpoch;
    final serverValues = [
      for (var i = 0; i < fetched.decoded.servers.length; i++)
        await _serverValues(fetched.decoded.servers[i], id, i, now),
    ];
    final enc = await _cipher.encrypt(clean);
    await _d.transaction((tx) async {
      await tx.update(
        'subscriptions',
        {'url_enc': enc, 'name': Uri.parse(clean).host},
        where: 'id = ?',
        whereArgs: [id],
      );
      await _applyFetch(tx, id, fetched, serverValues, now);
    });
    return RefreshResult.ok(fetched.decoded.servers.length, fetched.decoded.skipped.length);
  }

  /// Renames a server added by hand or a WireGuard / OpenVPN profile (a subscription's servers
  /// take their names from the panel at every update, so they are not renamed).
  Future<void> renameServer(int id, String name) async {
    final n = name.trim();
    if (n.isEmpty) return;
    final r = await _d.query('servers', columns: ['config_enc', 'subscription_id'], where: 'id = ?', whereArgs: [id]);
    if (r.isEmpty || r.first['subscription_id'] != null) return;
    final stored = await _cipher.decrypt(r.first['config_enc']! as String);
    // A profile keeps its name inside what is stored too (so a backup restores it).
    final renamed = renameStored(stored, n);
    await _d.update(
      'servers',
      {'name': n, if (renamed != null) 'config_enc': await _cipher.encrypt(renamed)},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Replaces a profile's stored content (e.g. new OpenVPN username / password); same id.
  Future<void> replaceProfile(int id, ServerSpec s) async {
    await _d.update(
      'servers',
      {
        'name': s.name,
        'protocol': s.protocol,
        'host_hint': s.hostHint,
        'secret_ref': s.protocolLabel,
        'config_enc': await _cipher.encrypt(s.link),
        'dedup_key_hash': await _hash(s.dedupKey),
      },
      where: 'id = ? AND subscription_id IS NULL',
      whereArgs: [id],
    );
  }

  /// Adds a WireGuard / OpenVPN profile at the end of the list (an identical one is reused).
  Future<int> addProfile(ServerSpec s) async {
    final hash = await _hash(s.dedupKey);
    final dup = await _d.query(
      'servers',
      columns: ['id'],
      where: 'subscription_id IS NULL AND dedup_key_hash = ?',
      whereArgs: [hash],
    );
    if (dup.isNotEmpty) return dup.first['id']! as int;
    final last = await _d.rawQuery('SELECT MAX(sort_order) AS m FROM servers WHERE subscription_id IS NULL');
    final order = ((last.first['m'] as int?) ?? 0) + 1;
    return _d.insert('servers', await _serverValues(s, null, order, DateTime.now().millisecondsSinceEpoch));
  }

  Future<void> deleteSubscription(int id) => _d.delete('subscriptions', where: 'id = ?', whereArgs: [id]);
}

List<String> _decodeInfo(String? json) {
  if (json == null || json.isEmpty) return const [];
  try {
    return (jsonDecode(json) as List<dynamic>).whereType<String>().toList();
  } on Object {
    return const [];
  }
}
