import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/relative_time.dart';
import '../../domain/entities/notice.dart';
import 'notice_category_ui.dart';

/// One notice in the list. Tapping it opens the full text in place, under the title. Swiping it
/// either way flips read ↔ unread (bonus); the card springs back, it is never removed.
///
/// Unread stands out without relying on colour: a bold title, a "New" label and an accent bar.
/// A read card has a regular-weight, muted title and none of the three.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.now,
    required this.expanded,
    required this.onTap,
    required this.onToggleRead,
  });

  final Notice notice;

  /// The server's time, for "2 h ago".
  final DateTime now;

  final bool expanded;
  final VoidCallback onTap;

  /// Swipe (or the screen reader's "Mark as read / unread" action).
  final VoidCallback onToggleRead;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final textTheme = Theme.of(context).textTheme;
    final language = context.locale.languageCode;
    final unread = !notice.isRead;
    final time = context.relativeTimeText(notice.publishedAt, now);
    final category = context.tr(notice.category.labelKey);

    // One sentence for a screen reader instead of four loose pieces ("Title", "New", …):
    // "Unread. Exam reminder. 2 h ago, Exams", plus the full text once the card is open.
    final summary = context.tr(
      'notices.cardSemantics',
      namedArgs: {
        'status': context.tr(unread ? 'notices.unread' : 'notices.read'),
        'title': notice.title.of(language),
        'time': time,
        'category': category,
      },
    );

    return Semantics(
      container: true,
      button: true,
      expanded: expanded,
      label: expanded ? '$summary. ${notice.body.of(language)}' : summary,
      onTap: onTap,
      excludeSemantics: true,
      // A swipe cannot be done with a screen reader, so the same action is offered in its menu.
      customSemanticsActions: {
        CustomSemanticsAction(
          label: context.tr(unread ? 'notices.markRead' : 'notices.markUnread'),
        ): onToggleRead,
      },
      child: Dismissible(
        key: ValueKey('swipe-${notice.id}'),
        // Do the action, then answer "don't remove": the card slides back into place.
        confirmDismiss: (_) async {
          onToggleRead();
          return false;
        },
        background: _SwipeBackground(
          unread: unread,
          alignment: AlignmentDirectional.centerStart,
        ),
        secondaryBackground: _SwipeBackground(
          unread: unread,
          alignment: AlignmentDirectional.centerEnd,
        ),
        child: Material(
          color: colors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: BorderSide(color: colors.border),
          ),
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _IconTile(notice: notice),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    notice.title.of(language),
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: unread
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                      color: unread
                                          ? colors.ink
                                          : colors.inkMuted,
                                    ),
                                  ),
                                ),
                                if (unread) ...[
                                  const SizedBox(width: AppSpacing.sm),
                                  const _NewLabel(),
                                ],
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '$time · $category',
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.inkMuted,
                              ),
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOut,
                              alignment: Alignment.topCenter,
                              child: expanded
                                  ? Padding(
                                      padding: const EdgeInsets.only(
                                        top: AppSpacing.sm,
                                      ),
                                      child: Text(
                                        notice.body.of(language),
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: colors.ink,
                                        ),
                                      ),
                                    )
                                  : const SizedBox(width: double.infinity),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (unread)
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: AppSpacing.xs,
                    child: ColoredBox(color: colors.brand),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What shows under a card while it is swiped: what letting go will do.
class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.unread, required this.alignment});

  /// The card is unread now, so the swipe marks it read (and the other way round).
  final bool unread;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          Icon(
            unread
                ? Icons.mark_email_read_outlined
                : Icons.mark_email_unread_outlined,
            color: colors.primary,
          ),
          Text(
            context.tr(unread ? 'notices.markRead' : 'notices.markUnread'),
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: colors.primary),
          ),
        ],
      ),
    );
  }
}

/// The category icon on a soft square. Greyed on a read card.
class _IconTile extends StatelessWidget {
  const _IconTile({required this.notice});

  final Notice notice;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: notice.isRead ? colors.background : colors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Icon(
        notice.category.icon,
        size: 22,
        color: notice.isRead ? colors.inkMuted : colors.brand,
      ),
    );
  }
}

/// "● New" on unread cards.
class _NewLabel extends StatelessWidget {
  const _NewLabel();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: colors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: colors.brand,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            context.tr('notices.newLabel'),
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: colors.primary, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
