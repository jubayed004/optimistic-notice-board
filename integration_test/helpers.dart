import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/app_locales.dart';
import 'package:notice_101/app/app_overrides.dart';
import 'package:notice_101/core/debug/debug_sheet.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/screens/notices_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Starts the real app the way `main.dart` does (real mock API with its 5 s delay, real storage),
/// from a clean phone: no saved read flags, English.
Future<void> startApp(WidgetTester tester) async {
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();

  await tester.pumpWidget(
    ProviderScope(
      overrides: appOverrides(prefs),
      child: EasyLocalization(
        supportedLocales: AppLocales.supported,
        path: AppLocales.translationsPath,
        fallbackLocale: AppLocales.en,
        startLocale: AppLocales.en,
        child: const NoticeApp(),
      ),
    ),
  );
}

/// Waits (real time) until [finder] finds something, then until the screen is still.
Future<void> waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final end = DateTime.now().add(timeout);
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) {
      throw TimeoutException('Not found: $finder');
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Waits [duration] of real time with the screen running (animations, snackbars).
Future<void> hold(WidgetTester tester, Duration duration) async {
  final end = DateTime.now().add(duration);
  while (DateTime.now().isBefore(end)) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await tester.pump();
  }
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Presses and holds [finder] for real time. `tester.longPress` counts the hold on the test's
/// clock, which a live app on a simulator does not follow.
Future<void> holdDown(WidgetTester tester, Finder finder) async {
  final gesture = await tester.startGesture(tester.getCenter(finder));
  await hold(tester, const Duration(milliseconds: 900));
  await gesture.up();
  await tester.pumpAndSettle();
}

/// The notice list (not the sideways chip row).
Finder get noticeList => find
    .descendant(
      of: find.byType(RefreshIndicator),
      matching: find.byType(Scrollable),
    )
    .first;

/// Scrolls the list until [title] is on screen.
Future<void> scrollTo(WidgetTester tester, String title) async {
  await tester.scrollUntilVisible(
    find.text(title),
    150,
    scrollable: noticeList,
  );
  await tester.pumpAndSettle();
}

/// Opens the debug sheet, flips the switches named, then closes it with [reload] (the sheet's
/// "Reload from scratch") or without.
///
/// The sheet is opened the way the title's long-press opens it, but by a direct call: a second
/// simulated long-press on a live simulator is not reliable (the first one is, see the tour).
Future<void> debugSheet(
  WidgetTester tester, {
  List<String> flip = const [],
  bool reload = false,
}) async {
  final context = tester.element(find.byType(NoticesScreen));
  final container = ProviderScope.containerOf(context);
  unawaited(
    showDebugSheet(
      context,
      onReload: container.read(noticesControllerProvider.notifier).retry,
    ),
  );
  await waitFor(tester, find.text('Debug switches'));
  for (final label in flip) {
    await tap(tester, find.text(label));
  }
  if (reload) {
    await tap(tester, find.text('Reload from scratch'));
  } else {
    await closeSheet(tester);
  }
}

/// Clears the snackbar ("Couldn't … · RETRY" ones stay until dismissed).
Future<void> hideSnackBar(WidgetTester tester) async {
  ScaffoldMessenger.of(tester.element(find.byType(NoticesScreen)))
      .hideCurrentSnackBar();
  await tester.pumpAndSettle();
}

/// Closes the open debug sheet.
Future<void> closeSheet(WidgetTester tester) async {
  Navigator.of(tester.element(find.text('Debug switches'))).pop();
  await tester.pumpAndSettle();
}
