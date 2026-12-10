import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/app/app_locales.dart';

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

  for (final brightness in Brightness.values) {
    testWidgets(
      'meets Flutter\'s accessibility guidelines (${brightness.name})',
      (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        final semantics = tester.ensureSemantics();

        await pumpApp(tester, repository: repository);
        await tester.tap(find.text('Title a'));
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        repository.succeed();
        await tester.pumpAndSettle();
        semantics.dispose();
      },
    );
  }

  testWidgets('a screen reader hears each card as one sentence', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, repository: repository);

    expect(
      tester.getSemantics(find.byKey(const ValueKey('a'))),
      isSemantics(
        label: 'Unread. Title a. 12 h ago, General',
        isButton: true,
        isExpanded: false,
        hasTapAction: true,
      ),
    );
    expect(
      find.bySemanticsLabel('Read. Title c. 12 h ago, General'),
      findsOneWidget,
    );

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byKey(const ValueKey('a'))),
      isSemantics(
        // Opened: now read, and the full text is part of what is read out.
        label: 'Read. Title a. 12 h ago, General. Body a',
        isButton: true,
        isExpanded: true,
        hasTapAction: true,
      ),
    );

    repository.succeed();
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  testWidgets('a screen reader hears about the attachment', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(
      tester,
      repository: FakeNoticeRepository([
        testNotice('a', link: 'https://example.com/notice-101/notes.pdf'),
      ]),
    );

    expect(
      find.bySemanticsLabel(
        'Unread. Title a. 12 h ago, General. Attachment: notes.pdf',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('the unread count is read out in words', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester, repository: repository);

    expect(find.bySemanticsLabel(RegExp('2 unread')), findsOneWidget);
    semantics.dispose();
  });

  for (final locale in AppLocales.supported) {
    testWidgets(
      'large text (200 %) on a small phone fits (${locale.languageCode})',
      (tester) async {
        tester.view
          ..physicalSize = const Size(360, 640)
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await pumpApp(tester, locale: locale, repository: repository);
        await tester.tap(find.byKey(const ValueKey('a')));
        await tester.pumpAndSettle();

        // A RenderFlex overflow would have failed the test by now.
        expect(tester.takeException(), isNull);
        repository.succeed();
        await tester.pumpAndSettle();
      },
    );
  }
}
