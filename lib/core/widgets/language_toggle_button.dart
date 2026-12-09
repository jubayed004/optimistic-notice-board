import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_locales.dart';

/// Switches between English and Bangla. easy_localization remembers the choice across restarts.
class LanguageToggleButton extends StatelessWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isBangla = context.locale == AppLocales.bn;
    return IconButton(
      tooltip: context.tr('settings.switchLanguage'),
      icon: const Icon(Icons.translate),
      onPressed: () =>
          context.setLocale(isBangla ? AppLocales.en : AppLocales.bn),
    );
  }
}
