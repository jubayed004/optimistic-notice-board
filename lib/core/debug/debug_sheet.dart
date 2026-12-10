import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'debug_switches.dart';

/// Opens the debug switches. Debug builds only: the screen opens it from a long-press on the
/// title, so it never shows in a release.
Future<void> showDebugSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => const DebugSheet(),
  );
}

class DebugSheet extends ConsumerWidget {
  const DebugSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final switches = ref.watch(debugSwitchesProvider);

    // DebugSwitches is a ChangeNotifier: rebuild when a switch flips (including the one-shot
    // ones turning themselves off).
    return ListenableBuilder(
      listenable: switches,
      builder: (context, _) => SafeArea(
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
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}
