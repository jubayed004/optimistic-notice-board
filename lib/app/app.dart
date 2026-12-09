import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/theme_mode_controller.dart';
import 'router.dart';

/// The root widget: puts theme, language and router together.
class NoticeApp extends ConsumerWidget {
  const NoticeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.tr('app.title'),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeControllerProvider),
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: [
        // easy_localization's own delegate (our en.json / bn.json). The rest of its list is the
        // old flutter_localizations set, built for package:flutter/material; Flutter 3.50 moved
        // Material to package:material_ui, whose delegates carry the Bangla Material strings.
        context.localizationDelegates.first,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
