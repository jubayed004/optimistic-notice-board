import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/app_locales.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/failures/failure.dart';

import '../../../helpers/fake_notice_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeNoticeRepository repository;

  setUp(() {
    repository = FakeNoticeRepository([
      testNotice('a'),
      testNotice('b'),
      testNotice('c', isRead: true),
    ]);
  });

  /// The number on the Unread chip.
  Finder unreadBadge(String count) =>
      find.descendant(of: find.byType(ChoiceChip), matching: find.text(count));

  group('states', () {
    testWidgets('loading shows the skeleton until the notices arrive', (
      tester,
    ) async {
      repository.holdLoad = Completer<void>();
      await pumpApp(tester, repository: repository);

      expect(find.bySemanticsLabel('Loading notices'), findsOneWidget);
      expect(find.text('Title a'), findsNothing);

      repository.holdLoad!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Title a'), findsOneWidget);
    });

    testWidgets('no notices shows the empty view', (tester) async {
      await pumpApp(tester, repository: FakeNoticeRepository([]));

      expect(find.text('No notices yet'), findsOneWidget);
    });

    testWidgets('a failed load shows the error view, and Retry loads', (
      tester,
    ) async {
      repository.failNextLoad = Failure.network;
      await pumpApp(tester, repository: repository);

      expect(find.text("Couldn't load notices"), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Title a'), findsOneWidget);
    });

    testWidgets('the list shows unread and read cards, and the count', (
      tester,
    ) async {
      await pumpApp(tester, repository: repository);

      expect(find.text('Title a'), findsOneWidget);
      expect(find.text('Title c'), findsOneWidget);
      expect(find.text('New'), findsNWidgets(2));
      expect(unreadBadge('2'), findsOneWidget);
      expect(find.text('12 h ago · General'), findsNWidgets(3));
    });
  });

  group('opening a notice', () {
    testWidgets('expands it in place and counts the badge down at once', (
      tester,
    ) async {
      await pumpApp(tester, repository: repository);
      expect(find.text('Body a'), findsNothing);

      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();

      expect(find.text('Body a'), findsOneWidget);
      expect(unreadBadge('1'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);

      repository.succeed();
      await tester.pumpAndSettle();
      expect(unreadBadge('1'), findsOneWidget);
    });

    testWidgets('a failed save makes it unread again and offers Retry', (
      tester,
    ) async {
      await pumpApp(tester, repository: repository);

      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      repository.fail();
      await tester.pumpAndSettle();

      expect(find.text("Couldn't mark as read"), findsOneWidget);
      expect(find.text('New'), findsNWidgets(2));
      expect(unreadBadge('2'), findsOneWidget);
      // The card stays open; only the read flag went back.
      expect(find.text('Body a'), findsOneWidget);

      await tester.tap(find.text('RETRY'));
      await tester.pumpAndSettle();
      expect(repository.saveCalls, ['a', 'a']);
      expect(unreadBadge('1'), findsOneWidget);

      repository.succeed();
      await tester.pumpAndSettle();
    });
  });

  group('swipe', () {
    testWidgets('marks read at once, and Undo marks it unread again', (
      tester,
    ) async {
      await pumpApp(tester, repository: repository);

      await tester.drag(find.text('Title a'), const Offset(500, 0));
      await tester.pumpAndSettle();

      expect(find.text('Marked as read'), findsOneWidget);
      expect(tester.widget<SnackBar>(find.byType(SnackBar)).persist, isFalse);
      expect(
        find.text('Title a'),
        findsOneWidget,
        reason: 'the card is not removed',
      );
      expect(unreadBadge('1'), findsOneWidget);

      await tester.tap(find.text('UNDO'));
      await tester.pumpAndSettle();
      expect(unreadBadge('2'), findsOneWidget);
      expect(repository.saveCalls, ['a']);
      expect(repository.unreadCalls, ['a']);

      repository
        ..succeed()
        ..succeed();
      await tester.pumpAndSettle();
      expect(unreadBadge('2'), findsOneWidget);
    });

    testWidgets('a read card swipes back to unread', (tester) async {
      await pumpApp(tester, repository: repository);

      await tester.drag(find.text('Title c'), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(find.text('Marked as unread'), findsOneWidget);
      expect(unreadBadge('3'), findsOneWidget);
      repository.succeed();
      await tester.pumpAndSettle();
    });
  });

  group('attachment', () {
    const link = 'https://example.com/notice-101/exam-routine.pdf';

    testWidgets('an opened notice with a link shows a chip that copies it', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied =
                (call.arguments as Map<Object?, Object?>)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpApp(
        tester,
        repository: FakeNoticeRepository([
          testNotice('a', isRead: true, link: link),
        ]),
      );

      // Closed: only the paperclip hint, no chip yet.
      expect(find.byIcon(Icons.attach_file), findsOneWidget);
      expect(find.text('exam-routine.pdf'), findsNothing);

      await tester.tap(find.text('Title a'));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(ActionChip, 'exam-routine.pdf'),
        findsOneWidget,
      );

      await tester.tap(find.text('exam-routine.pdf'));
      await tester.pumpAndSettle();
      expect(copied, link);
      expect(find.text('Link copied'), findsOneWidget);
      // The chip's tap did not reach the card: it is still open.
      expect(find.text('Body a'), findsOneWidget);
    });

    testWidgets('a notice without a link has no chip', (tester) async {
      await pumpApp(tester, repository: repository);
      await tester.tap(find.text('Title c'));
      await tester.pumpAndSettle();

      expect(find.byType(ActionChip), findsNothing);
      expect(find.byIcon(Icons.attach_file), findsNothing);
    });
  });

  group('filters and mark all read', () {
    testWidgets('Unread shows only unread notices', (tester) async {
      await pumpApp(tester, repository: repository);

      await tester.tap(find.text('Unread'));
      await tester.pumpAndSettle();

      expect(find.text('Title a'), findsOneWidget);
      expect(find.text('Title c'), findsNothing);
    });

    testWidgets('a category chip shows only that category', (tester) async {
      await pumpApp(
        tester,
        repository: FakeNoticeRepository([
          testNotice('a', category: NoticeCategory.exams),
          testNotice('b', category: NoticeCategory.classes),
        ]),
      );

      await tester.tap(find.widgetWithText(ChoiceChip, 'Exams'));
      await tester.pumpAndSettle();
      expect(find.text('Title a'), findsOneWidget);
      expect(find.text('Title b'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'General'));
      await tester.pumpAndSettle();
      expect(find.text('No notices yet'), findsOneWidget);
    });

    testWidgets('mark all read empties Unread: "You\'re all caught up"', (
      tester,
    ) async {
      await pumpApp(tester, repository: repository);
      await tester.tap(find.text('Unread'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mark all read'));
      await tester.pumpAndSettle();
      expect(find.text("You're all caught up"), findsOneWidget);

      repository.succeed();
      await tester.pumpAndSettle();
      final button = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'Mark all read'),
      );
      expect(button.onPressed, isNull, reason: 'nothing left to mark');
    });
  });

  testWidgets('Bangla shows Bangla text and Bangla digits', (tester) async {
    await pumpApp(tester, locale: AppLocales.bn, repository: repository);

    expect(find.text('শিরোনাম a'), findsOneWidget);
    expect(unreadBadge('২'), findsOneWidget);
    expect(find.text('১২ ঘণ্টা আগে · সাধারণ'), findsNWidgets(3));
  });

  testWidgets('fits a small phone (360 × 640) in Bangla', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpApp(tester, locale: AppLocales.bn, repository: repository);
    await tester.tap(find.text('শিরোনাম a'));
    await tester.pumpAndSettle();

    // A RenderFlex overflow would have failed the test by now.
    expect(tester.takeException(), isNull);
    repository.succeed();
    await tester.pumpAndSettle();
  });

  testWidgets('a long-press on the title opens the debug switches', (
    tester,
  ) async {
    await pumpApp(tester, repository: repository);

    await tester.longPress(find.text('Notices'));
    await tester.pumpAndSettle();

    expect(find.text('Debug switches'), findsOneWidget);
    expect(find.text('Fail the next save once'), findsOneWidget);
  });

  testWidgets('"Fail the next load" + Reload shows the error view', (
    tester,
  ) async {
    await pumpApp(tester, repository: repository);
    await tester.longPress(find.text('Notices'));
    await tester.pumpAndSettle();

    // The switches drive the mock API; this test's fake repository fails the load itself.
    repository.failNextLoad = Failure.server;
    await tester.tap(find.text('Reload from scratch'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load notices"), findsOneWidget);
  });
}
