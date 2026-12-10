import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// The loading state: grey cards shaped like the real ones (a square tile and two lines each).
/// It stays for as long as the load takes: the mock's full 5 seconds.
class NoticeListSkeleton extends StatelessWidget {
  const NoticeListSkeleton({super.key});

  static const _rows = 6;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.tr('states.loading'),
      child: ExcludeSemantics(
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          itemCount: _rows,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, index) => _SkeletonCard(
            // Vary the title width a little, so it reads as a list and not a pattern.
            titleWidth: index.isEven ? 0.7 : 0.55,
          ),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.titleWidth});

  final double titleWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget box({double? width, required double height}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colors.skeleton,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          box(width: 40, height: 40),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  box(width: constraints.maxWidth * titleWidth, height: 14),
                  const SizedBox(height: AppSpacing.sm),
                  box(width: constraints.maxWidth * 0.35, height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
