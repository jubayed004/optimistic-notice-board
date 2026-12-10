import 'package:freezed_annotation/freezed_annotation.dart';

part 'localized_text.freezed.dart';

/// One piece of text in both app languages, as the API sends it (`title_en` / `title_bn`).
///
/// The notice keeps both, so switching the language changes the text at once, without a reload.
@freezed
abstract class LocalizedText with _$LocalizedText {
  const factory LocalizedText({required String en, required String bn}) =
      _LocalizedText;

  const LocalizedText._();

  /// The text for [languageCode] (`'en'` or `'bn'`); English for any other code.
  String of(String languageCode) => languageCode == 'bn' ? bn : en;
}
