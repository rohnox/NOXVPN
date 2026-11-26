import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../ui/widgets.dart';
import '../routing/routing_widgets.dart' show ReconnectBanner;
import 'battery_state.dart';
import 'settings_mode.dart';
import 'settings_registry.dart';

/// Opens one group of the Settings tab. [focusRow] (a [SettingRow.id], from search or a link row)
/// scrolls to that row and lights it up for a moment, even when it is an Advanced row in Simple mode.
void openSettingsGroup(BuildContext context, SettingGroup group, {String? focusRow}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SettingsGroupPage(group: group, focusRow: focusRow),
    ),
  );
}

/// The page of one group: its rows, in blocks (rounded cards), Advanced rows only in Advanced mode.
class SettingsGroupPage extends ConsumerStatefulWidget {
  const SettingsGroupPage({super.key, required this.group, this.focusRow});

  final SettingGroup group;
  final String? focusRow;

  @override
  ConsumerState<SettingsGroupPage> createState() => _SettingsGroupPageState();
}

class _SettingsGroupPageState extends ConsumerState<SettingsGroupPage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _keys = <String, GlobalKey>{};
  late final _flash = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.group == SettingGroup.connection) ref.read(batteryUnrestrictedProvider.notifier).refresh();
    if (widget.focusRow != null) WidgetsBinding.instance.addPostFrameCallback((_) => _show());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _flash.dispose();
    super.dispose();
  }

  // back from a system dialog / settings page: read the real battery state again
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.group == SettingGroup.connection) {
      ref.read(batteryUnrestrictedProvider.notifier).refresh();
    }
  }

  Future<void> _show() async {
    final ctx = _keys[widget.focusRow]?.currentContext;
    if (ctx == null || !mounted) return;
    await Scrollable.ensureVisible(ctx, alignment: .3, duration: const Duration(milliseconds: 300));
    if (mounted) _flash.forward();
  }

  Widget _wrap(SettingRow r, Widget built) {
    final key = _keys.putIfAbsent(r.id, GlobalKey.new);
    // the value key lets tests count where each row is rendered
    final child = KeyedSubtree(key: ValueKey('setting-row:${r.id}'), child: built);
    if (r.id != widget.focusRow) return KeyedSubtree(key: key, child: child);
    final glow = context.tokens.a2;
    return KeyedSubtree(
      key: key,
      child: AnimatedBuilder(
        animation: _flash,
        child: child,
        builder: (context, child) {
          final pulse = 1 - (2 * _flash.value - 1).abs(); // 0 -> 1 -> 0 over the animation
          return ColoredBox(
            color: glow.withValues(alpha: .28 * pulse),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final advanced = ref.watch(settingsAdvancedProvider);
    final mine = [
      for (final r in settingRows)
        if (r.group == widget.group && (r.available?.call(ref) ?? true)) r,
    ];
    final shown = [
      for (final r in mine)
        if (!r.advanced || advanced || r.id == widget.focusRow) r,
    ];
    final hidden = mine.length - shown.length;

    // consecutive rows with the same block number share a card
    final blocks = <List<SettingRow>>[];
    for (final r in shown) {
      if (blocks.isNotEmpty && blocks.last.first.block == r.block) {
        blocks.last.add(r);
      } else {
        blocks.add([r]);
      }
    }

    Widget one(SettingRow r) => _wrap(r, r.build(RowCtx(context, ref, r.advanced ? l.settingsAdvanced : null)));

    Widget blockWidget(List<SettingRow> rows) {
      final first = rows.first;
      final parts = <Widget>[];
      var run = <Widget>[];
      void flush() {
        if (run.isNotEmpty) parts.add(ListGroup(children: run));
        run = <Widget>[];
      }

      for (final r in rows) {
        if (r.standalone) {
          flush();
          parts.add(one(r));
        } else {
          run.add(one(r));
        }
      }
      flush();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (first.blockLabel != null) SectionLabel(first.blockLabel!(l)),
          for (var i = 0; i < parts.length; i++) ...[if (i > 0) const SizedBox(height: 10), parts[i]],
          if (first.blockNote != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(first.blockNote!(l), style: Theme.of(context).textTheme.bodySmall),
            ),
        ],
      );
    }

    final reconnects = {SettingGroup.connection, SettingGroup.routing, SettingGroup.cores}.contains(widget.group);
    return SubPage(
      title: groupTitle(l, widget.group),
      children: [
        if (reconnects) const ReconnectBanner(),
        for (final b in blocks) blockWidget(b),
        if (shown.isEmpty) Text(l.settingsEmptyGroup, style: Theme.of(context).textTheme.bodySmall),
        if (hidden > 0 && shown.isNotEmpty) Text(l.settingsMoreAdvanced, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
