// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_list_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NoticeListResponseDto _$NoticeListResponseDtoFromJson(
  Map<String, dynamic> json,
) => _NoticeListResponseDto(
  serverTime: DateTime.parse(json['server_time'] as String),
  notices: (json['notices'] as List<dynamic>)
      .map((e) => NoticeDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$NoticeListResponseDtoToJson(
  _NoticeListResponseDto instance,
) => <String, dynamic>{
  'server_time': instance.serverTime.toIso8601String(),
  'notices': instance.notices,
};
