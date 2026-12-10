import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/localized_number.dart';
import '../controllers/notices_controller.dart';
import '../controllers/notices_view_controller.dart';

/// All · Unread [n] · Exams · Classes · General, in one row that scrolls sideways when it does
/// not fit. The number is the unread badge: it counts down the moment a card is opened.
class NoticeFilterChips extends ConsumerWidget {
  const NoticeFilterChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(
      noticesViewControllerProvider.select((view) => view.filter),
    );
    final unread = ref.watch(unreadCountProvider);
    final view = ref.read(noticesViewControllerProvider.notifier);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          ChoiceChip(
            label: Text(context.tr('filters.all')),
            selected: filter == NoticeFilter.all,
            onSelected: (_) => view.selectFilter(NoticeFilter.all),
          ),
          ChoiceChip(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.tr('filters.unread')),
                if (unread > 0) ...[
                  const SizedBox(width: AppSpacing.sm),
                  _CountBadge(count: unread),
                ],
              ],
            ),
            selected: filter == NoticeFilter.unread,
            onSelected: (_) => view.selectFilter(NoticeFilter.unread),
          ),
          for (final category in NoticeFilter.values.where(
            (filter) => filter.category != null,
          ))
            ChoiceChip(
              label: Text(context.tr('filters.${category.name}')),
              selected: filter == category,
              onSelected: (_) => view.selectFilter(category),
            ),
        ],
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        context.number(count),
        // Read out as "2 unread", not a bare "2".
        semanticsLabel: context.tr(
          'notices.unreadCount',
          args: [context.number(count)],
        ),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: colors.onPrimary, fontWeight: FontWeight.w700),
      ),
    );
  }
}
