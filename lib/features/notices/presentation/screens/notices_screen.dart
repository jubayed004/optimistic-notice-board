import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/debug/debug_sheet.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/language_toggle_button.dart';
import '../../../../core/widgets/status_view.dart';
import '../../../../core/widgets/theme_toggle_button.dart';
import '../../domain/failures/failure.dart';
import '../controllers/notices_controller.dart';
import '../controllers/notices_view_controller.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_filter_chips.dart';
import '../widgets/notice_list_skeleton.dart';

/// Text in the app bar grows with the phone's text size up to this much, and no further, so the
/// title and the actions still fit a 360 dp phone at 200 %. The list itself scales fully.
const _appBarMaxTextScale = 1.2;

/// The one screen of the app: header, chips and the list, in its loading, error, empty and data
/// states.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notices = ref.watch(noticesControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: MediaQuery.withClampedTextScaling(
          maxScaleFactor: _appBarMaxTextScale,
          child: GestureDetector(
            // Debug builds only: the switches that make the next load or save fail.
            onLongPress: kDebugMode
                ? () => showDebugSheet(
                    context,
                    onReload: ref
                        .read(noticesControllerProvider.notifier)
                        .retry,
                  )
                : null,
            behavior: HitTestBehavior.opaque,
            // A 48 dp tall target, like every other control.
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: kMinInteractiveDimension,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                child: Text(context.tr('app.title')),
              ),
            ),
          ),
        ),
        actions: const [
          _MarkAllReadButton(),
          LanguageToggleButton(),
          ThemeToggleButton(),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const NoticeFilterChips(),
            Expanded(
              // Order matters: Riverpod keeps the last list inside a loading or error state.
              // A full (re)load shows the skeleton and then the error view, even if a list was
              // there before. Pull to refresh never enters these states: it keeps the list and
              // shows a snackbar on failure.
              child: switch (notices) {
                AsyncValue(isLoading: true) => const NoticeListSkeleton(),
                AsyncValue(hasError: true) => _LoadError(
                  onRetry: ref.read(noticesControllerProvider.notifier).retry,
                ),
                _ => const _NoticeList(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Runs a save, and if it fails shows the brief's snackbar ("Couldn't mark as read · RETRY").
/// RETRY runs [retry] (or [action] again), with the same snackbar if that fails too.
Future<void> _runSave(
  BuildContext context,
  Future<Failure?> Function() action, {
  required String failedKey,
  Future<Failure?> Function()? retry,
}) async {
  // Taken before the await: the save can take 5 seconds.
  final messenger = ScaffoldMessenger.of(context);
  final failure = await action();
  if (failure == null || !context.mounted) return;

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(context.tr(failedKey)),
        action: SnackBarAction(
          label: context.tr('feedback.retry'),
          onPressed: () => _runSave(
            context,
            retry ?? action,
            failedKey: failedKey,
            retry: retry,
          ),
        ),
      ),
    );
}

/// A swipe: flips the notice at once and offers Undo ("Marked as read · UNDO"). If the save
/// fails, the Undo snackbar is replaced by the usual "Couldn't … · RETRY".
Future<void> _toggleRead(
  BuildContext context,
  NoticesController controller,
  String id,
  bool read,
) {
  Future<Failure?> save(bool read) =>
      read ? controller.markRead(id) : controller.markUnread(id);
  String failedKey(bool read) =>
      read ? 'feedback.markReadFailed' : 'feedback.markUnreadFailed';

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        // A snackbar with an action stays until dismissed (Flutter 3.29+). An Undo should
        // time out like any other; the "Couldn't … · RETRY" ones do stay, on purpose.
        persist: false,
        content: Text(
          context.tr(read ? 'feedback.markedRead' : 'feedback.markedUnread'),
        ),
        action: SnackBarAction(
          label: context.tr('feedback.undo'),
          onPressed: () =>
              _runSave(context, () => save(!read), failedKey: failedKey(!read)),
        ),
      ),
    );
  return _runSave(context, () => save(read), failedKey: failedKey(read));
}

class _MarkAllReadButton extends ConsumerWidget {
  const _MarkAllReadButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Zero while loading, while "mark all" runs, and when everything is read: nothing to do.
    final unread = ref.watch(unreadCountProvider);
    final view = ref.read(noticesViewControllerProvider.notifier);

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _appBarMaxTextScale,
      child: TextButton(
        onPressed: unread == 0
            ? null
            : () => _runSave(
                context,
                view.markAllRead,
                failedKey: 'feedback.markAllReadFailed',
              ),
        child: Text(context.tr('notices.markAllRead')),
      ),
    );
  }
}

class _NoticeList extends ConsumerWidget {
  const _NoticeList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(noticesControllerProvider).requireValue;
    final visible = ref.watch(visibleNoticesProvider);
    final expandedId = ref.watch(
      noticesViewControllerProvider.select((view) => view.expandedId),
    );
    final filter = ref.watch(
      noticesViewControllerProvider.select((view) => view.filter),
    );
    final view = ref.read(noticesViewControllerProvider.notifier);
    final controller = ref.read(noticesControllerProvider.notifier);

    return RefreshIndicator(
      onRefresh: () =>
          _runSave(context, view.refresh, failedKey: 'feedback.refreshFailed'),
      child: visible.isEmpty
          ? _ScrollableCenter(
              // "All caught up" is only for the Unread chip; anywhere else, nothing to show.
              child: state.notices.isEmpty || filter != NoticeFilter.unread
                  ? StatusView(
                      icon: Icons.campaign_outlined,
                      title: context.tr('states.emptyTitle'),
                      body: context.tr('states.emptyBody'),
                    )
                  : StatusView(
                      icon: Icons.done_all,
                      title: context.tr('states.caughtUpTitle'),
                      body: context.tr('states.caughtUpBody'),
                    ),
            )
          : ListView.separated(
              // Pull to refresh works even when the list is shorter than the screen.
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              itemCount: visible.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final notice = visible[index];
                return NoticeCard(
                  key: ValueKey(notice.id),
                  notice: notice,
                  now: state.serverTime,
                  expanded: notice.id == expandedId,
                  onTap: () => _runSave(
                    context,
                    () => view.toggle(notice.id),
                    failedKey: 'feedback.markReadFailed',
                    // Retry only saves again; it does not close or reopen the card.
                    retry: () => controller.markRead(notice.id),
                  ),
                  onToggleRead: () => _toggleRead(
                    context,
                    controller,
                    notice.id,
                    !notice.isRead,
                  ),
                );
              },
            ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _ScrollableCenter(
      child: StatusView(
        icon: Icons.warning_amber_rounded,
        isError: true,
        title: context.tr('states.errorTitle'),
        body: context.tr('states.errorBody'),
        action: FilledButton(
          onPressed: onRetry,
          child: Text(context.tr('states.retry')),
        ),
      ),
    );
  }
}

/// Centres [child] in the space left, and stays scrollable so pull to refresh still works.
class _ScrollableCenter extends StatelessWidget {
  const _ScrollableCenter({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: child),
        ),
      ),
    );
  }
}
