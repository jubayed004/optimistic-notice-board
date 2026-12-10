import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

const _banglaDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

/// Writes the digits 0–9 in [text] as Bangla digits when [languageCode] is `bn`.
String localizeDigits(String text, String languageCode) {
  if (languageCode != 'bn') return text;
  return text.replaceAllMapped(
    RegExp('[0-9]'),
    (match) => _banglaDigits[int.parse(match[0]!)],
  );
}

extension LocalizedNumber on BuildContext {
  /// `6` in English, `৬` in Bangla. Rebuilds the widget when the language changes.
  String number(int value) => localizeDigits('$value', locale.languageCode);
}
