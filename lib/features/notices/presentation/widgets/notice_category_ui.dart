import 'package:material_ui/material_ui.dart';

import '../../domain/entities/notice_category.dart';

/// How a category looks on screen. Kept out of the domain, which knows nothing about icons.
extension NoticeCategoryUi on NoticeCategory {
  IconData get icon => switch (this) {
    NoticeCategory.exams => Icons.assignment_outlined,
    NoticeCategory.classes => Icons.school_outlined,
    NoticeCategory.general => Icons.campaign_outlined,
  };

  /// `filters.exams`, … (the chips use the same words).
  String get labelKey => 'filters.$name';
}
