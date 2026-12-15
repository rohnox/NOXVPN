import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/nox_api.dart';
import '../../ui/widgets.dart';
import '../settings/providers.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';

const _kLastUpdateCheck = 'update.lastCheckMs';
const _autoCheckInterval = Duration(hours: 6);
const _updaterChannel = MethodChannel('app.vpnclient/updater');

/// Bundled core versions displayed alongside the app version in Settings.
const bundledCoresLabel = 'sing-box 1.14.4 · Xray-core';

/// Parsed update metadata returned by `GET https://my.noxapp.ir/api/v1/app/version`.
class AppUpdateInfo {
  const AppUpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.downloadUrl,
    required this.changelog,
    required this.forceUpdate,
    required this.hasUpdate,
  });

  final String currentVersion;
  final String latestVersion;
  final String downloadUrl;
  final String changelog;
  final bool forceUpdate;
  final bool hasUpdate;
}

/// Semantic version comparison: returns `< 0` when [latest] is newer than [current],
/// `0` when equal, `> 0` when [current] is newer. Handles optional leading `v` and `+build` suffix.
int compareAppVersions(String current, String latest) {
  List<int> parse(String raw) {
    var clean = raw.trim();
    if (clean.startsWith('v') || clean.startsWith('V')) clean = clean.substring(1);
    final plus = clean.indexOf('+');
    if (plus >= 0) clean = clean.substring(0, plus);
    final dash = clean.indexOf('-');
    if (dash >= 0) clean = clean.substring(0, dash);
    return clean.split('.').map((p) => int.tryParse(p.trim()) ?? 0).toList();
  }

  final a = parse(current);
  final b = parse(latest);
  final len = a.length > b.length ? a.length : b.length;
  for (var i = 0; i < len; i++) {
    final x = i < a.length ? a[i] : 0;
    final y = i < b.length ? b[i] : 0;
    if (x != y) return x.compareTo(y);
  }
  return 0;
}

bool isValidUpdateUrl(String url) {
  final u = Uri.tryParse(url.trim());
  return u != null && (u.scheme == 'https' || u.scheme == 'http') && u.host.isNotEmpty;
}

/// Resolves the APK download URL strictly to the configured site download endpoint:
/// - Relative paths (`/api/v1/downloads/nox-android.apk`) are resolved against [baseUrl].
/// - Empty or legacy GitHub URLs fall back to `<baseUrl>/api/v1/downloads/nox-android.apk`.
String resolveUpdateDownloadUrl(String rawUrl, String baseUrl, {bool isWindows = false}) {
  final cleanBase = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
  final defaultFile = isWindows ? 'nox-windows.exe' : 'nox-android.apk';
  final trimmed = rawUrl.trim();
  if (trimmed.isEmpty) {
    return '$cleanBase/api/v1/downloads/$defaultFile';
  }
  if (trimmed.startsWith('/')) {
    return '$cleanBase$trimmed';
  }
  final parsed = Uri.tryParse(trimmed);
  if (parsed != null && parsed.host.toLowerCase().contains('github.com')) {
    return '$cleanBase/api/v1/downloads/$defaultFile';
  }
  return trimmed;
}

/// Checks `GET <noxApiBaseUrl>/api/v1/app/version` for a newer Android release hosted on the site.
/// Returns `null` when skipped (throttled automatic check), unconfigured, or unreachable.
Future<AppUpdateInfo?> checkForAppUpdate(WidgetRef ref, {required bool manual}) async {
  final baseUrl = ref.read(noxApiBaseUrlProvider).trim();
  if (baseUrl.isEmpty) return null;

  final settings = ref.read(settingsRepositoryProvider);
  final nowMs = DateTime.now().millisecondsSinceEpoch;
  if (!manual) {
    final lastMs = int.tryParse(settings.get(_kLastUpdateCheck) ?? '') ?? 0;
    if (nowMs - lastMs < _autoCheckInterval.inMilliseconds) return null;
  }

  String currentVersion;
  try {
    currentVersion = (await PackageInfo.fromPlatform()).version;
  } on Object {
    currentVersion = '0.0.0';
  }

  final cleanBase = baseUrl.replaceAll(RegExp(r'/+$'), '');
  final uri = Uri.parse('$cleanBase/api/v1/app/version');
  final client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 6)
    ..findProxy = (_) => 'DIRECT';
  try {
    final req = await client.getUrl(uri).timeout(const Duration(seconds: 6));
    req.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final res = await req.close().timeout(const Duration(seconds: 6));
    if (res.statusCode != 200) return null;
    final body = await res.transform(utf8.decoder).join().timeout(const Duration(seconds: 6));
    final json = jsonDecode(body);
    if (json is! Map<String, dynamic>) return null;
    final isWin = Platform.isWindows;
    final platformNode = isWin ? json['windows'] : json['android'];
    if (platformNode is! Map<String, dynamic>) return null;

    final latest = '${platformNode['latestVersion'] ?? ''}'.trim();
    final rawDownloadUrl = '${platformNode['downloadUrl'] ?? ''}'.trim();
    final downloadUrl = resolveUpdateDownloadUrl(rawDownloadUrl, cleanBase, isWindows: isWin);
    final changelog = '${platformNode['changelog'] ?? ''}'.trim();
    final forceUpdate = platformNode['forceUpdate'] == true;

    await settings.set(_kLastUpdateCheck, '$nowMs');

    final hasUpdate =
        latest.isNotEmpty && isValidUpdateUrl(downloadUrl) && compareAppVersions(currentVersion, latest) < 0;

    return AppUpdateInfo(
      currentVersion: currentVersion,
      latestVersion: latest.isEmpty ? currentVersion : latest,
      downloadUrl: downloadUrl,
      changelog: changelog,
      forceUpdate: forceUpdate,
      hasUpdate: hasUpdate,
    );
  } on Object {
    return null;
  } finally {
    client.close(force: true);
  }
}

/// Presents a sleek dark-glass update bottom sheet with release notes, in-app APK download with
/// live progress bar and native Android installer launch (plus a browser download fallback).
Future<void> showAppUpdateSheet(BuildContext context, AppUpdateInfo info) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    isDismissible: !info.forceUpdate,
    enableDrag: !info.forceUpdate,
    builder: (c) => PopScope(
      canPop: !info.forceUpdate,
      child: _AppUpdateSheetBody(info: info),
    ),
  );
}

enum _DownloadPhase { idle, downloading, ready, permissionRequired, error }

class _AppUpdateSheetBody extends StatefulWidget {
  const _AppUpdateSheetBody({required this.info});

  final AppUpdateInfo info;

  @override
  State<_AppUpdateSheetBody> createState() => _AppUpdateSheetBodyState();
}

class _AppUpdateSheetBodyState extends State<_AppUpdateSheetBody> {
  _DownloadPhase _phase = _DownloadPhase.idle;
  int _receivedBytes = 0;
  int _totalBytes = -1;
  String? _downloadedPath;
  String? _errorText;
  HttpClient? _activeClient;
  bool _cancelled = false;

  @override
  void dispose() {
    _cancelled = true;
    _activeClient?.close(force: true);
    super.dispose();
  }

  String _formatMb(int bytes) {
    if (bytes <= 0) return '0.0';
    return (bytes / (1024 * 1024)).toStringAsFixed(1);
  }

  Future<void> _openInBrowser() async {
    final uri = Uri.tryParse(widget.info.downloadUrl);
    if (uri != null) {
      unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
    }
    if (!widget.info.forceUpdate && mounted) {
      Navigator.of(context).pop();
    }
  }

  void _cancelDownload() {
    _cancelled = true;
    _activeClient?.close(force: true);
    _activeClient = null;
    if (mounted) {
      setState(() {
        _phase = _DownloadPhase.idle;
        _receivedBytes = 0;
        _totalBytes = -1;
        _errorText = null;
      });
    }
  }

  Future<void> _launchInstaller(String filePath) async {
    try {
      final res = await _updaterChannel.invokeMethod<String>('installApk', {'path': filePath});
      if (!mounted) return;
      if (res == 'permission_required') {
        setState(() {
          _phase = _DownloadPhase.permissionRequired;
          _errorText = null;
        });
      } else {
        setState(() {
          _phase = _DownloadPhase.ready;
          _errorText = null;
        });
      }
    } on MissingPluginException {
      await _openInBrowser();
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _DownloadPhase.error;
        _errorText = e.message ?? 'Install failed';
      });
    }
  }

  Future<void> _startInAppDownload() async {
    if (!Platform.isAndroid) {
      await _openInBrowser();
      return;
    }

    final uri = Uri.tryParse(widget.info.downloadUrl);
    if (uri == null) {
      setState(() {
        _phase = _DownloadPhase.error;
        _errorText = 'Invalid download URL';
      });
      return;
    }

    String? cacheDirPath;
    try {
      cacheDirPath = await _updaterChannel.invokeMethod<String>('getCacheDir');
    } on Object {
      cacheDirPath = null;
    }
    if (cacheDirPath == null || cacheDirPath.isEmpty) {
      await _openInBrowser();
      return;
    }

    _cancelled = false;
    setState(() {
      _phase = _DownloadPhase.downloading;
      _receivedBytes = 0;
      _totalBytes = -1;
      _errorText = null;
      _downloadedPath = null;
    });

    final updatesDir = Directory('$cacheDirPath/updates');
    updatesDir.createSync(recursive: true);
    final filePath = '${updatesDir.path}/nox-update.apk';
    final file = File(filePath);
    if (file.existsSync()) {
      file.deleteSync();
    }

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15)
      ..findProxy = (_) => 'DIRECT';
    _activeClient = client;

    IOSink? sink;
    try {
      final req = await client.getUrl(uri).timeout(const Duration(seconds: 20));
      final res = await req.close().timeout(const Duration(seconds: 30));
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw HttpException('HTTP ${res.statusCode}');
      }

      final total = res.contentLength;
      if (mounted) {
        setState(() {
          _totalBytes = total > 0 ? total : -1;
        });
      }

      final out = file.openWrite();
      sink = out;
      var received = 0;
      var lastUpdateMs = 0;

      await for (final chunk in res) {
        if (_cancelled) {
          await out.close();
          sink = null;
          if (file.existsSync()) file.deleteSync();
          return;
        }
        out.add(chunk);
        received += chunk.length;
        final nowMs = DateTime.now().millisecondsSinceEpoch;
        if (mounted && (nowMs - lastUpdateMs >= 100 || (total > 0 && received >= total))) {
          lastUpdateMs = nowMs;
          setState(() {
            _receivedBytes = received;
          });
        }
      }

      await out.flush();
      await out.close();
      sink = null;

      if (_cancelled) {
        if (file.existsSync()) file.deleteSync();
        return;
      }

      if (mounted) {
        setState(() {
          _receivedBytes = received;
          _downloadedPath = filePath;
          _phase = _DownloadPhase.ready;
        });
      }

      await _launchInstaller(filePath);
    } on Object catch (e) {
      try {
        await sink?.close();
      } on Object {
        // ignore close error
      }
      if (file.existsSync()) {
        try {
          file.deleteSync();
        } on Object {
          // ignore cleanup error
        }
      }
      if (!_cancelled && mounted) {
        setState(() {
          _phase = _DownloadPhase.error;
          _errorText = '$e';
        });
      }
    } finally {
      client.close(force: true);
      if (identical(_activeClient, client)) {
        _activeClient = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final fa = context.lang == 'fa';
    final t = context.tokens;
    final latestDisplay = info.latestVersion.startsWith('v') || info.latestVersion.startsWith('V')
        ? info.latestVersion
        : 'v${info.latestVersion}';
    final currentDisplay = info.currentVersion.startsWith('v') || info.currentVersion.startsWith('V')
        ? info.currentVersion
        : 'v${info.currentVersion}';

    final progress = (_totalBytes > 0) ? (_receivedBytes / _totalBytes).clamp(0.0, 1.0) : null;
    final percentText = progress != null ? '${(progress * 100).round()}%' : '';

    return Container(
      key: const Key('app-update-sheet'),
      decoration: BoxDecoration(
        color: t.base2,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(top: BorderSide(color: t.line2, width: 1.2)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.paddingOf(context).bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: t.line2, borderRadius: BorderRadius.circular(99)),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [t.btn1, t.btn2],
                  ),
                  border: Border.all(color: t.line2),
                  boxShadow: [BoxShadow(color: t.glow2, blurRadius: 14)],
                ),
                child: Icon(Icons.system_update_rounded, color: t.btx, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fa ? 'نسخه جدید NOX آماده است' : 'New NOX update available',
                      style: const TextStyle(color: ThemeTokens.text, fontSize: 15.5, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 3),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            currentDisplay,
                            style: const TextStyle(
                              color: ThemeTokens.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              fontFeatures: tabular,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: Icon(Icons.arrow_forward_rounded, size: 13, color: ThemeTokens.muted),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0x2610B981),
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(color: const Color(0x5934D399)),
                            ),
                            child: Text(
                              latestDisplay,
                              style: const TextStyle(
                                color: Color(0xFF34D399),
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                fontFeatures: tabular,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (info.changelog.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: t.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fa ? 'تغییرات نسخه جدید:' : "What's new:",
                    style: TextStyle(color: t.a1, fontSize: 11.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    info.changelog,
                    style: const TextStyle(color: ThemeTokens.text, fontSize: 12.5, height: 1.65),
                  ),
                ],
              ),
            ),
          ],
          if (_phase == _DownloadPhase.downloading) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: t.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        fa ? 'در حال دانلود نسخه جدید...' : 'Downloading update...',
                        style: const TextStyle(color: ThemeTokens.text, fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          _totalBytes > 0
                              ? '${_formatMb(_receivedBytes)} / ${_formatMb(_totalBytes)} MB · $percentText'
                              : '${_formatMb(_receivedBytes)} MB',
                          style: TextStyle(
                            color: t.a1,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            fontFeatures: tabular,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: t.line,
                      color: t.a1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: ThemeTokens.muted,
                  side: BorderSide(color: t.line2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _cancelDownload,
                child: Text(
                  fa ? 'لغو دانلود' : 'Cancel download',
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ] else ...[
            if (_phase == _DownloadPhase.permissionRequired) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0x1FF59E0B),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0x59FBBF24)),
                ),
                child: Text(
                  fa
                      ? 'فایل دانلود شد. لطفاً در صفحه بازشده مجوز «نصب برنامه‌های ناشناس» را فعال کنید و سپس دوباره روی دکمه نصب بزنید.'
                      : 'APK downloaded. Please allow installing unknown apps in Settings, then tap Install again.',
                  style: const TextStyle(color: Color(0xFFFCD34D), fontSize: 12, height: 1.55),
                ),
              ),
            ],
            if (_phase == _DownloadPhase.error) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0x1FEF4444),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0x59F87171)),
                ),
                child: Text(
                  fa
                      ? 'دانلود درون‌برنامه‌ای با خطا مواجه شد. می‌توانید دوباره تلاش کنید یا فایل را مستقیم با مرورگر دانلود کنید.'
                      : 'In-app download failed (${_errorText ?? ''}). You can retry or download in browser.',
                  style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12, height: 1.55),
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: t.btn1,
                  foregroundColor: t.btx,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: t.line2),
                  ),
                ),
                icon: Icon(
                  _downloadedPath != null ? Icons.system_update_rounded : Icons.download_rounded,
                  size: 20,
                ),
                label: Text(
                  _downloadedPath != null
                      ? (fa ? 'نصب نسخه جدید' : 'Install update')
                      : (fa ? 'دانلود و نصب مستقیم' : 'Download & install'),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                onPressed: () {
                  final path = _downloadedPath;
                  if (path != null) {
                    unawaited(_launchInstaller(path));
                  } else {
                    unawaited(_startInAppDownload());
                  }
                },
              ),
            ),
            if (Uri.tryParse(info.downloadUrl)?.host.isNotEmpty == true) ...[
              const SizedBox(height: 6),
              Text(
                fa
                    ? 'دانلود مستقیم از ${Uri.parse(info.downloadUrl).host}'
                    : 'Direct download from ${Uri.parse(info.downloadUrl).host}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: ThemeTokens.muted, fontSize: 10.5),
              ),
            ],
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: _openInBrowser,
                  child: Text(
                    fa ? 'دانلود با مرورگر' : 'Open in browser',
                    style: TextStyle(color: t.a1, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
                if (!info.forceUpdate) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      fa ? 'فعلاً نه' : 'Not now',
                      style: const TextStyle(color: ThemeTokens.muted, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
