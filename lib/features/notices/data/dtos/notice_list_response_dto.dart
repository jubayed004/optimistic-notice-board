import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice_dto.dart';

part 'notice_list_response_dto.freezed.dart';
part 'notice_list_response_dto.g.dart';

/// The body of `GET /notices`: `{ server_time, notices: [...] }`.
@freezed
abstract class NoticeListResponseDto with _$NoticeListResponseDto {
  const factory NoticeListResponseDto({
    @JsonKey(name: 'server_time') required DateTime serverTime,
    required List<NoticeDto> notices,
  }) = _NoticeListResponseDto;

  factory NoticeListResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeListResponseDtoFromJson(json);
}
