import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/localized_text.dart';
import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

/// One notice exactly as the API sends it (snake_case keys, one field per language).
@freezed
abstract class NoticeDto with _$NoticeDto {
  const factory NoticeDto({
    required String id,
    required String category,
    @JsonKey(name: 'title_en') required String titleEn,
    @JsonKey(name: 'title_bn') required String titleBn,
    @JsonKey(name: 'body_en') required String bodyEn,
    @JsonKey(name: 'body_bn') required String bodyBn,
    @JsonKey(name: 'published_at') required DateTime publishedAt,
    @JsonKey(name: 'is_read') required bool isRead,
    String? link,
  }) = _NoticeDto;

  const NoticeDto._();

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);

  /// The app's [Notice]. [isRead] is passed in because the repository decides it (server flag
  /// or saved on the phone).
  Notice toEntity({required bool isRead}) {
    return Notice(
      id: id,
      // A category added on the server later must not break the whole list.
      category:
          NoticeCategory.values.asNameMap()[category] ?? NoticeCategory.general,
      title: LocalizedText(en: titleEn, bn: titleBn),
      body: LocalizedText(en: bodyEn, bn: bodyBn),
      publishedAt: publishedAt,
      isRead: isRead,
      link: link,
    );
  }
}
