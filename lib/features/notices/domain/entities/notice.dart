import 'package:freezed_annotation/freezed_annotation.dart';

import 'localized_text.dart';
import 'notice_category.dart';

part 'notice.freezed.dart';

/// A single notice, as the app thinks about it.
///
/// Plain Dart, no JSON: turning API JSON into a [Notice] is the data layer's job.
@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required LocalizedText title,
    required LocalizedText body,
    required DateTime publishedAt,
    required bool isRead,

    /// An attachment link, when the notice has one (bonus: attachment chip).
    String? link,
  }) = _Notice;
}
