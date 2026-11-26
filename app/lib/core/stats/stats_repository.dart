import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';

/// One connection, with the byte counters the core reported (cumulative for the session).
class SessionRow {
  const SessionRow({
    required this.id,
    required this.startedAt,
    this.endedAt,
    required this.up,
    required this.down,
    this.serverId,
    this.serverName,
    this.endReason,
  });

  final int id;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int up, down;
  final int? serverId;
  final String? serverName;
  final String? endReason;

  Duration? get duration => endedAt?.difference(startedAt);
}

class DayTraffic {
  const DayTraffic(this.day, this.up, this.down);

  /// yyyy-MM-dd in the phone's time zone.
  final String day;
  final int up, down;

  int get total => up + down;
}

class ServerTraffic {
  const ServerTraffic(this.serverId, this.name, this.up, this.down);

  final int serverId;

  /// null = the server was deleted (or traffic in automatic mode before the core said which).
  final String? name;
  final int up, down;

  int get total => up + down;
}

String dayKey(DateTime t) {
  final l = t.toLocal();
  return '${l.year.toString().padLeft(4, '0')}-${l.month.toString().padLeft(2, '0')}-${l.day.toString().padLeft(2, '0')}';
}

/// Real traffic numbers only: every byte here was counted by the core.
///
/// The core reports totals for the running session; [record] turns them into increments, so a
/// session that went on while the app was closed is still counted completely when the app
/// comes back (the increment then lands on the day the app saw it).
class StatsRepository {
  StatsRepository(this._db);

  final AppDatabase _db;

  Database get _d => _db.db;

  /// Adds what the core counted for the session that started at [startedAt]. [up] / [down] are
  /// the session's totals so far. Returns the session id.
  Future<int> record({
    required DateTime startedAt,
    required int up,
    required int down,
    int? serverId,
    DateTime? now,
  }) async {
    final at = now ?? DateTime.now();
    return _d.transaction((tx) async {
      final start = startedAt.millisecondsSinceEpoch;
      final rows = await tx.query(
        'sessions',
        where: 'started_at = ? AND ended_at IS NULL',
        whereArgs: [start],
        limit: 1,
      );
      int id;
      int prevUp = 0, prevDown = 0;
      if (rows.isEmpty) {
        id = await tx.insert('sessions', {'started_at': start, 'server_id': serverId, 'bytes_up': 0, 'bytes_down': 0});
      } else {
        id = rows.first['id']! as int;
        prevUp = rows.first['bytes_up']! as int;
        prevDown = rows.first['bytes_down']! as int;
      }
      // Counters only grow within a session; a smaller number means the core restarted them.
      final dUp = up >= prevUp ? up - prevUp : up;
      final dDown = down >= prevDown ? down - prevDown : down;
      await tx.update(
        'sessions',
        {'bytes_up': prevUp + dUp, 'bytes_down': prevDown + dDown, 'server_id': ?serverId},
        where: 'id = ?',
        whereArgs: [id],
      );
      if (dUp > 0 || dDown > 0) {
        await tx.rawInsert(
          'INSERT INTO traffic_daily(day, server_id, bytes_up, bytes_down) VALUES (?, ?, ?, ?) '
          'ON CONFLICT(day, server_id) DO UPDATE SET bytes_up = bytes_up + excluded.bytes_up, '
          'bytes_down = bytes_down + excluded.bytes_down',
          [dayKey(at), serverId ?? 0, dUp, dDown],
        );
      }
      return id;
    });
  }

  /// Closes every open session (the tunnel stopped).
  Future<void> endOpen({String reason = 'disconnected', DateTime? now}) => _d.update('sessions', {
    'ended_at': (now ?? DateTime.now()).millisecondsSinceEpoch,
    'end_reason': reason,
  }, where: 'ended_at IS NULL');

  /// Upload / download per day, oldest first, for the last [days] days (missing days = 0).
  Future<List<DayTraffic>> daily(int days, {DateTime? now}) async {
    final today = now ?? DateTime.now();
    final keys = [for (var i = days - 1; i >= 0; i--) dayKey(DateTime(today.year, today.month, today.day - i))];
    final rows = await _d.rawQuery(
      'SELECT day, SUM(bytes_up) u, SUM(bytes_down) d FROM traffic_daily WHERE day >= ? GROUP BY day',
      [keys.first],
    );
    final by = {for (final r in rows) r['day']! as String: r};
    return [for (final k in keys) DayTraffic(k, (by[k]?['u'] as int?) ?? 0, (by[k]?['d'] as int?) ?? 0)];
  }

  /// Total since [from] (inclusive day), or everything when null.
  Future<DayTraffic> total({DateTime? from}) async {
    final rows = await _d.rawQuery(
      'SELECT COALESCE(SUM(bytes_up), 0) u, COALESCE(SUM(bytes_down), 0) d FROM traffic_daily'
      '${from == null ? '' : ' WHERE day >= ?'}',
      [if (from != null) dayKey(from)],
    );
    return DayTraffic(from == null ? '' : dayKey(from), rows.first['u']! as int, rows.first['d']! as int);
  }

  /// Traffic per server since [from], biggest first.
  Future<List<ServerTraffic>> perServer({DateTime? from, int limit = 10}) async {
    final rows = await _d.rawQuery(
      'SELECT t.server_id sid, s.name name, SUM(t.bytes_up) u, SUM(t.bytes_down) d FROM traffic_daily t '
      'LEFT JOIN servers s ON s.id = t.server_id ${from == null ? '' : 'WHERE t.day >= ? '}'
      'GROUP BY t.server_id ORDER BY (SUM(t.bytes_up) + SUM(t.bytes_down)) DESC LIMIT ?',
      [if (from != null) dayKey(from), limit],
    );
    return [
      for (final r in rows) ServerTraffic(r['sid']! as int, r['name'] as String?, r['u']! as int, r['d']! as int),
    ];
  }

  Future<List<SessionRow>> sessions({int limit = 20}) async {
    final rows = await _d.rawQuery(
      'SELECT x.*, s.name name FROM sessions x LEFT JOIN servers s ON s.id = x.server_id '
      'ORDER BY x.started_at DESC LIMIT ?',
      [limit],
    );
    return [
      for (final r in rows)
        SessionRow(
          id: r['id']! as int,
          startedAt: DateTime.fromMillisecondsSinceEpoch(r['started_at']! as int),
          endedAt: r['ended_at'] == null ? null : DateTime.fromMillisecondsSinceEpoch(r['ended_at']! as int),
          up: r['bytes_up']! as int,
          down: r['bytes_down']! as int,
          serverId: r['server_id'] as int?,
          serverName: r['name'] as String?,
          endReason: r['end_reason'] as String?,
        ),
    ];
  }

  Future<void> reset() => _d.transaction((tx) async {
    await tx.delete('traffic_daily');
    await tx.delete('sessions', where: 'ended_at IS NOT NULL');
  });
}
