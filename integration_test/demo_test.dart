import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// A ~30 s walk through the app at a human pace, for the screen recording.
/// `tool/record_demo.sh` runs it and records the simulator while it runs.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('demo', (tester) async {
    // Loading skeleton for the mock API's 5 s, then the list.
    await startApp(tester);
    await waitFor(tester, find.text('Class rescheduled'));
    await hold(tester, const Duration(milliseconds: 1000));

    // Open a notice: it expands in place and the Unread badge counts down at once.
    await tap(tester, find.text('Class rescheduled'));
    await hold(tester, const Duration(milliseconds: 1400));
    await tap(tester, find.text('Class rescheduled'));

    // Debug switches (long-press the title): quick network, and the next save fails.
    await holdDown(tester, find.text('Notices').first);
    await waitFor(tester, find.text('Debug switches'));
    await hold(tester, const Duration(milliseconds: 500));
    for (final label in [
      'Slow network (5 s delay)',
      'Fail the next save once',
    ]) {
      await tap(tester, find.text(label));
      await hold(tester, const Duration(milliseconds: 300));
    }
    await closeSheet(tester);

    // Open another: it rolls back to unread and the snackbar offers Retry.
    await scrollTo(tester, 'Exam reminder');
    await tester.tap(find.text('Exam reminder'));
    await waitFor(tester, find.text("Couldn't mark as read"));
    await hold(tester, const Duration(milliseconds: 1400));
    await tap(tester, find.text('RETRY'));
    await hold(tester, const Duration(milliseconds: 1000));
    await tap(tester, find.text('Exam reminder'));

    // Swipe it back to unread, then Undo.
    await tester.drag(find.text('Exam reminder'), const Offset(300, 0));
    await tester.pumpAndSettle();
    await hold(tester, const Duration(milliseconds: 1000));
    await tap(tester, find.text('UNDO'));
    await hold(tester, const Duration(milliseconds: 800));

    // Unread → Mark all read → "You're all caught up".
    await tester.fling(noticeList, const Offset(0, 2000), 3000);
    await tester.pumpAndSettle();
    await tap(tester, find.widgetWithText(ChoiceChip, 'Unread'));
    await hold(tester, const Duration(milliseconds: 700));
    await tap(tester, find.text('Mark all read'));
    await hold(tester, const Duration(milliseconds: 1400));
    await tap(tester, find.widgetWithText(ChoiceChip, 'All'));

    // Bangla and dark mode.
    await tap(tester, find.byIcon(Icons.translate));
    await hold(tester, const Duration(milliseconds: 1400));
    await tap(tester, find.byIcon(Icons.dark_mode_outlined));
    await hold(tester, const Duration(milliseconds: 1400));
  });
}
