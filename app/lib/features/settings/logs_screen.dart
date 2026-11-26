import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/advanced/logs.dart';
import '../../core/brand/brand_config.g.dart';
import '../../core/theme/app_theme.dart';
import '../../core/tunnel/tunnel_controller.dart';
import '../../ui/dialogs.dart';
import '../../ui/widgets.dart';
import 'appearance_screen.dart' show Segmented;

enum _Which { app, core, crash }

const _channel = MethodChannel('app.vpnclient/tunnel');

/// Android's record of how the app's last runs ended + Java crash traces + the core's crash
/// reports. '' without a native side.
Future<String> crashText(AppLogs? logs) async {
  String android;
  try {
    android = await _channel.invokeMethod<String>('crashReport') ?? '';
  } on Object {
    android = '';
  }
  final core = await logs?.coreCrashReports() ?? '';
  return [
    if (android.trim().isNotEmpty) android.trim(),
    if (core.isNotEmpty) '== core crash reports (Go)\n$core',
  ].join('\n\n');
}

/// Settings > Advanced > Log: what the app did and what the core said, to copy or save when
/// a connection fails. Stays on the phone unless the user copies or saves it.
class LogsScreen extends ConsumerStatefulWidget {
  const LogsScreen({super.key});

  @override
  ConsumerState<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends ConsumerState<LogsScreen> {
  _Which _which = _Which.app;
  String? _text;
  AppLogs? _logs;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final logs = await ref.read(appLogsProvider.future);
    final text = switch (_which) {
      _Which.crash => await crashText(logs),
      _ when logs == null => '',
      _Which.app => await logs.tail(logs.appPath),
      _Which.core => await logs.tail(logs.corePath),
    };
    if (mounted) {
      setState(() {
        _logs = logs;
        _text = text;
      });
    }
  }

  /// Both files together (what is copied / saved).
  Future<String> _both() async {
    final logs = _logs;
    if (logs == null) return '';
    return '== ${BrandConfig.shortName} app.log\n${await logs.tail(logs.appPath, lines: 2000)}\n\n'
        '== core.log\n${await logs.tail(logs.corePath, lines: 2000)}\n\n'
        '== crash\n${await crashText(logs)}\n';
  }

  void _toast(String s) => ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(s)));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final text = _text;
    return SubPage(
      title: l.logsTitle,
      children: [
        Text(l.logsBody, style: Theme.of(context).textTheme.bodySmall),
        Segmented<_Which>(
          value: _which,
          options: {_Which.app: l.logsApp, _Which.core: l.logsCore, _Which.crash: l.logsCrash},
          onChanged: (v) {
            setState(() => _which = v);
            _load();
          },
        ),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 160, maxHeight: 420),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: t.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: t.line2),
          ),
          child: text == null
              ? const Center(child: CircularProgressIndicator())
              : text.isEmpty
              ? Center(child: Text(l.logsEmpty, textAlign: TextAlign.center))
              : SingleChildScrollView(
                  reverse: true, // newest lines at the bottom, in view
                  child: SelectableText(
                    text,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 11, height: 1.35),
                  ),
                ),
        ),
        Row(
          children: [
            Expanded(
              child: GhostButton(small: true, icon: Icons.refresh_rounded, label: l.logsRefresh, onPressed: _load),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GhostButton(
                small: true,
                icon: Icons.copy_rounded,
                label: l.logsCopy,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: await _both()));
                  _toast(l.logsCopied);
                },
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: GhostButton(
                small: true,
                icon: Icons.save_alt_rounded,
                label: l.logsSave,
                onPressed: () async {
                  final bytes = utf8.encode(await _both());
                  final stamp = DateTime.now().toIso8601String().substring(0, 16).replaceAll(RegExp('[:T-]'), '');
                  try {
                    final saved = await FilePicker.saveFile(fileName: 'vpn-log-$stamp.txt', bytes: bytes);
                    if (saved != null) _toast(l.logsSaved);
                  } on Object {
                    // picker not available
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GhostButton(
                small: true,
                icon: Icons.delete_sweep_outlined,
                label: l.logsClear,
                onPressed: () async {
                  if (!await confirmDelete(context, l.logsClearConfirm)) return;
                  await _logs?.clear();
                  await _load();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
