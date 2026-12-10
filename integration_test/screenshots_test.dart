import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Walks the real app through every screen and state, and takes a screenshot of each.
///
///   fvm flutter drive --driver=test_driver/integration_test.dart \
///     --target=integration_test/screenshots_test.dart -d SIMULATOR_ID
///
/// The pictures land in docs/screenshots/ (see test_driver/integration_test.dart).
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shot(String name) => binding.takeScreenshot(name);

  testWidgets('screenshots of every screen', (tester) async {
    await startApp(tester);

    // Loading: the mock API answers after 5 s, the skeleton shows until then.
    await hold(tester, const Duration(seconds: 1));
    await shot('04-loading');

    await waitFor(tester, find.text('Class rescheduled'));
    await shot('01-notices');

    // Debug sheet (the real long-press on the title); make saves quick (0.5 s) for the rest.
    await holdDown(tester, find.text('Notices').first);
    await waitFor(tester, find.text('Debug switches'));
    await shot('12-debug');
    await tap(tester, find.text('Slow network (5 s delay)'));
    await closeSheet(tester);

    // Opened in place; the badge counts down at once.
    await tap(tester, find.text('Class rescheduled'));
    await shot('02-opened');
    await hold(tester, const Duration(seconds: 1));
    await tap(tester, find.text('Class rescheduled')); // close it again

    // Save failed: unread again, snackbar with Retry.
    await debugSheet(tester, flip: ['Fail the next save once']);
    await scrollTo(tester, 'Exam reminder');
    await tester.tap(find.text('Exam reminder'));
    await waitFor(tester, find.text("Couldn't mark as read"));
    await shot('03-save-failed');
    await tap(tester, find.text('Exam reminder')); // close it
    await hideSnackBar(tester);

    // Swipe: marks it read at once, the card springs back, Undo is offered.
    await tester.drag(find.text('Exam reminder'), const Offset(300, 0));
    await tester.pumpAndSettle();
    await hold(
      tester,
      const Duration(milliseconds: 800),
    ); // let the touch marker fade
    await shot('10-swipe-undo');
    await hideSnackBar(tester);

    // Attachment chip on a notice with a link.
    await scrollTo(tester, 'Exam routine published');
    await tap(tester, find.text('Exam routine published'));
    await hold(tester, const Duration(seconds: 1));
    await shot('11-attachment');
    await tap(tester, find.text('Exam routine published'));

    // Bangla, then dark (back in English).
    await tester.fling(noticeList, const Offset(0, 2000), 3000);
    await tester.pumpAndSettle();
    await tap(tester, find.byIcon(Icons.translate));
    await hold(tester, const Duration(milliseconds: 500));
    await shot('09-bangla');
    await tap(tester, find.byIcon(Icons.translate));
    await hold(tester, const Duration(milliseconds: 500));
    await tap(tester, find.byIcon(Icons.dark_mode_outlined));
    await hold(tester, const Duration(milliseconds: 500));
    await shot('08-dark');
    await tap(tester, find.byIcon(Icons.light_mode_outlined));

    // Unread → Mark all read → "You're all caught up".
    await tap(tester, find.widgetWithText(ChoiceChip, 'Unread'));
    await tap(tester, find.text('Mark all read'));
    await hold(tester, const Duration(seconds: 1));
    await shot('06-caught-up');
    await tap(tester, find.widgetWithText(ChoiceChip, 'All'));

    // Empty: the server returns no notices.
    await debugSheet(tester, flip: ['Empty response'], reload: true);
    await waitFor(tester, find.text('No notices yet'));
    await shot('05-empty');

    // Error: the next load fails once.
    await debugSheet(
      tester,
      flip: ['Empty response', 'Fail the next load once'],
      reload: true,
    );
    await waitFor(tester, find.text("Couldn't load notices"));
    await shot('07-error');

    // Retry works.
    await tap(tester, find.text('Retry'));
    await waitFor(tester, find.text('Class rescheduled'));
  });
}
