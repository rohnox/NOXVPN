import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';

/// Typed key/value settings stored in the `settings` table.
/// Values are cached in memory so the UI can read them synchronously.
class SettingsRepository {
  SettingsRepository._(this._db, this._cache);

  final AppDatabase _db;
  final Map<String, String> _cache;

  static const kTheme = 'theme';
  static const kLocale = 'locale'; // '' = system default
  static const kDigits = 'digits'; // local | latin
  static const kCalendar = 'calendar'; // jalali | gregorian
  static const kOnboarded = 'onboarded'; // '1' after the welcome screen

  static Future<SettingsRepository> load(AppDatabase db) async {
    final rows = await db.db.query('settings', columns: ['key', 'value']);
    return SettingsRepository._(db, {for (final r in rows) r['key']! as String: r['value']! as String});
  }

  String? get(String key) => _cache[key];

  Future<void> set(String key, String value) async {
    await _db.db.insert('settings', {
      'key': key,
      'value': value,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _cache[key] = value;
  }
}
