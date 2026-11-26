import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:vpn_app/core/db/app_database.dart';
import 'package:vpn_app/core/settings/settings_repository.dart';

void main() {
  final factory = databaseFactoryFfiNoIsolate;

  test('fresh database gets the latest schema', () async {
    final db = await AppDatabase.open(inMemoryDatabasePath, factory: factory);
    expect(await db.db.getVersion(), AppDatabase.schemaVersion);
    final tables = (await db.db.rawQuery("SELECT name FROM sqlite_master WHERE type='table'"))
        .map((r) => r['name'])
        .toSet();
    expect(tables, containsAll(['settings', 'subscriptions', 'servers', 'routing_rules', 'sessions', 'traffic_daily']));
    expect((await db.db.rawQuery('PRAGMA foreign_keys')).first.values.first, 1);
    await db.close();
  });

  test('settings survive closing and reopening the database', () async {
    final dir = await Directory.systemTemp.createTemp('vpnclient_db');
    final path = '${dir.path}/app.db';
    final db1 = await AppDatabase.open(path, factory: factory);
    await (await SettingsRepository.load(db1)).set(SettingsRepository.kTheme, 'aurora');
    await db1.close();

    final db2 = await AppDatabase.open(path, factory: factory);
    expect((await SettingsRepository.load(db2)).get(SettingsRepository.kTheme), 'aurora');
    await db2.close();
    await dir.delete(recursive: true);
  });

  test('deleting a subscription removes its servers (foreign key cascade)', () async {
    final db = await AppDatabase.open(inMemoryDatabasePath, factory: factory);
    final now = DateTime.now().millisecondsSinceEpoch;
    final subId = await db.db.insert('subscriptions', {
      'name': 's',
      'secret_ref': 'sub:1',
      'source': 'link',
      'created_at': now,
      'updated_at': now,
    });
    await db.db.insert('servers', {
      'subscription_id': subId,
      'name': 'de',
      'protocol': 'vless',
      'secret_ref': 'srv:1',
      'created_at': now,
    });
    await db.db.delete('subscriptions', where: 'id = ?', whereArgs: [subId]);
    expect(await db.db.query('servers'), isEmpty);
    await db.close();
  });

  test('opening a database from a newer app version fails loudly instead of losing data', () async {
    final dir = await Directory.systemTemp.createTemp('vpnclient_db');
    final path = '${dir.path}/app.db';
    final raw = await factory.openDatabase(path);
    await raw.setVersion(AppDatabase.schemaVersion + 5);
    await raw.close();
    await expectLater(AppDatabase.open(path, factory: factory), throwsA(isA<StateError>()));
    await dir.delete(recursive: true);
  });
}
