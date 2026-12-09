import 'package:material_ui/material_ui.dart';

/// The two languages the app speaks, and where their dictionaries live.
abstract final class AppLocales {
  static const en = Locale('en');
  static const bn = Locale('bn');

  static const supported = [en, bn];

  /// `en.json` and `bn.json`; every text the user sees comes from these files.
  static const translationsPath = 'assets/translations';
}
