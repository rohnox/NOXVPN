import 'dart:convert';
import 'dart:io';

/// Two small log files in the app's private folder, so a failed connection can be explained:
///  app.log  – what the app did (connect, server type, result, error) — no links, keys or passwords
///  core.log – sing-box's own log of the last connections (problems only, or every connection
///             when "detailed log" is on)
/// Nothing leaves the phone unless the user copies or saves it.
class AppLogs {
  AppLogs(this.dir);

  /// `<filesDir>/logs`
  final String dir;

  static const maxBytes = 512 * 1024;

  String get appPath => '$dir/app.log';
  String get corePath => '$dir/core.log';

  /// sing-box `log` block that writes into [corePath].
  Map<String, Object?> coreLogConfig({required bool detailed}) => {
    // debug: WireGuard writes its handshake (sent / answered / timed out) only at this level
    'level': detailed ? 'debug' : 'warn',
    'timestamp': true,
    'output': corePath,
  };

  /// Keeps both files small: a file over [maxBytes] keeps only its last half.
  Future<void> trim() async {
    await Directory(dir).create(recursive: true);
    for (final p in [appPath, corePath]) {
      final f = File(p);
      if (!f.existsSync()) continue;
      final len = await f.length();
      if (len <= maxBytes) continue;
      final raf = await f.open();
      try {
        await raf.setPosition(len - maxBytes ~/ 2);
        final tail = await raf.read(maxBytes ~/ 2);
        await raf.close();
        final text = utf8.decode(tail, allowMalformed: true);
        final cut = text.indexOf('\n');
        await f.writeAsString(cut >= 0 ? text.substring(cut + 1) : text);
      } on Object {
        await raf.close().catchError((_) => raf);
        await f.writeAsString('');
      }
    }
  }

  /// One line in app.log, with the local time.
  Future<void> add(String line, {DateTime? at}) async {
    try {
      await Directory(dir).create(recursive: true);
      final t = (at ?? DateTime.now()).toIso8601String().substring(0, 19).replaceFirst('T', ' ');
      await File(appPath).writeAsString('$t  $line\n', mode: FileMode.append, flush: true);
    } on Object {
      // a log must never break the connection
    }
  }

  /// The last [lines] lines of a file ('' when it does not exist).
  Future<String> tail(String path, {int lines = 400}) async {
    final f = File(path);
    if (!f.existsSync()) return '';
    final all = (await f.readAsString()).split('\n');
    return all.skip(all.length > lines ? all.length - lines : 0).join('\n').trimRight();
  }

  /// Size of core.log now; a later [coreErrors] call reads only what came after it.
  Future<int> coreLength() async {
    final f = File(corePath);
    return f.existsSync() ? f.length() : 0;
  }

  /// Everything the core wrote after [from] (bytes), at most the last 512 KB.
  Future<String> coreSince(int from) async {
    final f = File(corePath);
    if (!f.existsSync()) return '';
    final len = await f.length();
    var start = from > len ? 0 : from;
    if (len - start > maxBytes) start = len - maxBytes;
    final raf = await f.open();
    try {
      await raf.setPosition(start);
      return utf8.decode(await raf.read(len - start), allowMalformed: true);
    } finally {
      await raf.close();
    }
  }

  /// The core's last error lines written after [from] (bytes), newest last, without the time
  /// and level prefix: what is shown under "connection failed". Null when there is none.
  Future<String?> coreErrors({int from = 0, int max = 2}) async {
    final f = File(corePath);
    if (!f.existsSync()) return null;
    final len = await f.length();
    final start = from > len ? 0 : from;
    final raf = await f.open();
    String text;
    try {
      await raf.setPosition(start);
      text = utf8.decode(await raf.read(len - start), allowMalformed: true);
    } finally {
      await raf.close();
    }
    final found = <String>[];
    for (final raw in text.split('\n')) {
      final line = raw.replaceAll(RegExp(r'\x1b\[[0-9;]*m'), '');
      final m = RegExp(r'\b(ERROR|FATAL|PANIC)\b\s*(.*)$').firstMatch(line);
      if (m == null) continue;
      // drop the "[1234567 5ms] " connection id
      var msg = m[2]!.replaceFirst(RegExp(r'^\[\d+[^\]]*\]\s*'), '').trim();
      if (msg.length > 300) msg = '${msg.substring(0, 300)}…';
      if (msg.isNotEmpty) {
        found
          ..remove(msg)
          ..add(msg);
      }
    }
    if (found.isEmpty) return null;
    return found.skip(found.length > max ? found.length - max : 0).join('\n');
  }

  /// The core's own crash reports (Go panics), saved by the core in `<filesDir>/core`:
  /// the current CrashReport-*.log and the archived crash_reports. Only the crash texts — the
  /// configuration snapshot the core keeps next to them holds server keys and is never read.
  Future<String> coreCrashReports() async {
    final core = Directory('${Directory(dir).parent.path}/core');
    if (!core.existsSync()) return '';
    final files = <File>[
      for (final e in core.listSync(recursive: true))
        if (e is File &&
            e.path.toLowerCase().endsWith('.log') &&
            !e.path.toLowerCase().contains('configuration') &&
            e.lengthSync() > 0)
          e,
    ]..sort((a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()));
    final out = StringBuffer();
    for (final f in files.skip(files.length > 4 ? files.length - 4 : 0)) {
      final text = utf8.decode(await f.readAsBytes(), allowMalformed: true);
      final name = f.path.replaceAll(r'\', '/').split('/core/').last;
      out
        ..writeln('-- $name (${f.lastModifiedSync().toIso8601String().substring(0, 19)})')
        ..writeln(text.length > 8000 ? text.substring(text.length - 8000) : text);
    }
    return out.toString().trimRight();
  }

  Future<void> clear() async {
    for (final p in [appPath, corePath]) {
      final f = File(p);
      if (f.existsSync()) await f.writeAsString('');
    }
  }
}

/// What WireGuard's own log lines (debug level) say about a failed connection:
/// [TunnelErrors]-style code wg_no_traffic / wg_no_handshake, or wg_need_detail when the log
/// does not contain the handshake (normal log level).
String wireGuardDiagnosis(String coreText) {
  final t = coreText.toLowerCase();
  if (t.contains('received handshake response')) return 'wg_no_traffic';
  if (t.contains('sending handshake initiation') || t.contains('handshake did not complete')) return 'wg_no_handshake';
  return 'wg_need_detail';
}
