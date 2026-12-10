import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/app_locales.dart';
import 'package:notice_101/app/app_overrides.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Starts the whole app the way `main.dart` does, in the given language.
Future<void> pumpApp(
  WidgetTester tester, {
  Locale locale = AppLocales.en,
}) async {
  // easy_localization stores the chosen language in shared_preferences; start each test clean.
  SharedPreferences.setMockInitialValues({});
  // The asset cache keeps the file reads of the previous test, which belong to that test's
  // clock and never finish in this one. Start with an empty cache.
  rootBundle.clear();
  EasyLocalization.logger.enableBuildModes = [];
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: appOverrides(prefs),
      child: EasyLocalization(
        supportedLocales: AppLocales.supported,
        path: AppLocales.translationsPath,
        fallbackLocale: AppLocales.en,
        startLocale: locale,
        child: const NoticeApp(),
      ),
    ),
  );
  await settle(tester);
}

/// Waits until the app is on screen. EasyLocalization shows nothing until it has read the
/// translation file, and that read runs on the real clock, so give it real time in small steps.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 50 && find.byType(Scaffold).evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Taps, letting the work the tap starts run on the real clock (changing the language reads the
/// other translation file), then waits for the screen to settle.
Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.runAsync(() async {
    await tester.tap(finder);
    await Future<void>.delayed(const Duration(milliseconds: 100));
  });
  await tester.pumpAndSettle();
}
