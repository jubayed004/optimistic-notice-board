import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/language_toggle_button.dart';
import '../../../../core/widgets/theme_toggle_button.dart';

/// The one screen of the app. For now only the header; the list and its states come in Step 6.
class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('app.title')),
        actions: const [LanguageToggleButton(), ThemeToggleButton()],
      ),
    );
  }
}
