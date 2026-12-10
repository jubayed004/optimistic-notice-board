import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'debug_switches.dart';

/// Opens the debug switches. Debug builds only: the screen opens it from a long-press on the
/// title, so it never shows in a release.
///
/// [onReload] loads the list again from scratch (skeleton, then data or the error view). Pull to
/// refresh keeps the old list on a failure, so this is how "Fail the next load" shows the error
/// view without restarting the app (which would reset the switches).
Future<void> showDebugSheet(
  BuildContext context, {
  required VoidCallback onReload,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    // Lets the sheet be as tall as its content (up to the screen); it scrolls beyond that.
    isScrollControlled: true,
    builder: (_) => DebugSheet(onReload: onReload),
  );
}

class DebugSheet extends ConsumerWidget {
  const DebugSheet({super.key, required this.onReload});

  final VoidCallback onReload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final switches = ref.watch(debugSwitchesProvider);

    // DebugSwitches is a ChangeNotifier: rebuild when a switch flips (including the one-shot
    // ones turning themselves off).
    return ListenableBuilder(
      listenable: switches,
      builder: (context, _) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  context.tr('debug.title'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              SwitchListTile(
                title: Text(context.tr('debug.failNextLoad')),
                value: switches.failNextLoad,
                onChanged: (value) => switches.failNextLoad = value,
              ),
              SwitchListTile(
                title: Text(context.tr('debug.failNextSave')),
                value: switches.failNextSave,
                onChanged: (value) => switches.failNextSave = value,
              ),
              SwitchListTile(
                title: Text(context.tr('debug.emptyResponse')),
                value: switches.emptyResponse,
                onChanged: (value) => switches.emptyResponse = value,
              ),
              SwitchListTile(
                title: Text(context.tr('debug.slowNetwork')),
                value: switches.delay == DebugSwitches.normalDelay,
                onChanged: (value) => switches.delay = value
                    ? DebugSwitches.normalDelay
                    : DebugSwitches.shortDelay,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: FilledButton.tonal(
                  onPressed: () {
                    Navigator.of(context).pop();
                    onReload();
                  },
                  child: Text(context.tr('debug.reload')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
