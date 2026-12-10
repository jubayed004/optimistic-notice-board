import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/entities/notice_category.dart';
import 'package:notice_101/features/notices/domain/failures/failure.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/controllers/notices_view_controller.dart';

import '../../../helpers/fake_notice_repository.dart';

void main() {
  late FakeNoticeRepository repository;
  late ProviderContainer container;

  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);
  NoticesViewController view() =>
      container.read(noticesViewControllerProvider.notifier);
  int unread() => container.read(unreadCountProvider);
  bool isReadOnScreen(String id) => container
      .read(noticesControllerProvider)
      .requireValue
      .shown
      .singleWhere((notice) => notice.id == id)
      .isRead;
  List<String> visibleIds() => container
      .read(visibleNoticesProvider)
      .map((notice) => notice.id)
      .toList();

  /// Lets the microtasks run (a finished save updates the state on the next one).
  Future<void> flush() => Future<void>.delayed(Duration.zero);

  setUp(() async {
    repository = FakeNoticeRepository([
      testNotice('a'),
      testNotice('b'),
      testNotice('c', isRead: true),
    ]);
    container = ProviderContainer.test(
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
    );
    // Keep the auto-dispose providers alive, as the screen would.
    container.listen(visibleNoticesProvider, (_, _) {});
    container.listen(unreadCountProvider, (_, _) {});
    await container.read(noticesControllerProvider.future);
  });

  group('load', () {
    test('loads the notices and counts the unread ones', () {
      expect(visibleIds(), ['a', 'b', 'c']);
      expect(unread(), 2);
    });

    test(
      'a failed load stays an error (no automatic retry) until Retry',
      () async {
        repository.failNextLoad = Failure.network;
        container.invalidate(noticesControllerProvider);
        await expectLater(
          container.read(noticesControllerProvider.future),
          throwsA(Failure.network),
        );

        await Future<void>.delayed(const Duration(milliseconds: 500));
        expect(
          container.read(noticesControllerProvider).error,
          Failure.network,
        );
        expect(repository.loadCalls, 2);

        await controller().retry();
        expect(container.read(noticesControllerProvider).hasValue, isTrue);
      },
    );

    test('a failed refresh keeps the list and returns the failure', () async {
      repository.failNextLoad = Failure.network;

      expect(await controller().refresh(), Failure.network);
      expect(visibleIds(), ['a', 'b', 'c']);
    });
  });

  group('markRead', () {
    test('shows read at once, before the server answers', () async {
      final save = controller().markRead('a');

      expect(isReadOnScreen('a'), isTrue);
      expect(unread(), 1);

      repository.succeed();
      expect(await save, isNull);
      expect(isReadOnScreen('a'), isTrue);
      expect(
        container.read(noticesControllerProvider).requireValue.pending,
        isEmpty,
      );
    });

    test('rolls back when the save fails', () async {
      final save = controller().markRead('a');
      expect(unread(), 1);

      repository.fail();

      expect(await save, Failure.server);
      expect(isReadOnScreen('a'), isFalse);
      expect(unread(), 2);
    });

    test('a double tap sends one save', () async {
      final first = controller().markRead('a');
      final second = controller().markRead('a');

      expect(await second, isNull);
      expect(repository.saveCalls, ['a']);
      repository.succeed();
      await first;
    });

    test('a notice that is already read sends nothing', () async {
      expect(await controller().markRead('c'), isNull);
      expect(repository.saveCalls, isEmpty);
    });
  });

  group('markUnread (swipe) and Undo', () {
    test('shows unread at once, and rolls back on failure', () async {
      final save = controller().markUnread('c');
      expect(isReadOnScreen('c'), isFalse);
      expect(unread(), 3);

      repository.fail();
      expect(await save, Failure.server);
      expect(isReadOnScreen('c'), isTrue);
    });

    test('an already unread notice sends nothing', () async {
      expect(await controller().markUnread('a'), isNull);
      expect(repository.unreadCalls, isEmpty);
    });

    test('Undo while the first save still runs ends where Undo says', () async {
      final read = controller().markRead('a');
      final undo = controller().markUnread('a');
      expect(isReadOnScreen('a'), isFalse);

      // The first save lands, but the newer Undo is still on its way: keep showing unread.
      repository.succeed();
      await read;
      expect(isReadOnScreen('a'), isFalse);

      repository.succeed();
      await undo;
      expect(isReadOnScreen('a'), isFalse);
      expect(
        container.read(noticesControllerProvider).requireValue.pending,
        isEmpty,
      );
    });

    test('a failed Undo leaves the first change in place', () async {
      final read = controller().markRead('a');
      final undo = controller().markUnread('a');

      repository.succeed();
      await read;
      repository.fail();
      expect(await undo, Failure.server);

      expect(isReadOnScreen('a'), isTrue);
    });
  });

  group('markAllRead', () {
    test('shows all read at once, and rolls back on failure', () async {
      final save = controller().markAllRead();
      expect(unread(), 0);

      repository.fail();

      expect(await save, Failure.server);
      expect(unread(), 2);
    });

    test('a rollback undoes only its own change', () async {
      // "a" is saved successfully while "mark all" is still running …
      final markA = controller().markRead('a');
      final markAll = controller().markAllRead();
      repository.succeed();
      await markA;

      // … then "mark all" fails: only "b" goes back to unread.
      repository.fail();
      await markAll;

      expect(isReadOnScreen('a'), isTrue);
      expect(isReadOnScreen('b'), isFalse);
    });

    test(
      'a failed single save under a successful "mark all" stays read',
      () async {
        final markA = controller().markRead('a');
        final markAll = controller().markAllRead();

        repository.fail();
        await markA;
        expect(
          isReadOnScreen('a'),
          isTrue,
          reason: '"mark all" is still saving',
        );

        repository.succeed();
        await markAll;
        expect(isReadOnScreen('a'), isTrue);
        expect(unread(), 0);
      },
    );

    test('a second tap while it runs sends nothing', () async {
      final first = controller().markAllRead();
      expect(await controller().markAllRead(), isNull);
      expect(repository.markAllCalls, 1);
      repository.succeed();
      await first;
    });
  });

  group('view', () {
    test(
      'opening a card expands it and marks it read; tapping again closes it',
      () async {
        final open = view().toggle('a');
        expect(container.read(noticesViewControllerProvider).expandedId, 'a');
        expect(unread(), 1);
        repository.succeed();
        await open;

        await view().toggle('a');
        expect(
          container.read(noticesViewControllerProvider).expandedId,
          isNull,
        );
        expect(repository.saveCalls, ['a']);
      },
    );

    test('only one card is open at a time', () async {
      final openA = view().toggle('a');
      final openB = view().toggle('b');

      expect(container.read(noticesViewControllerProvider).expandedId, 'b');
      repository
        ..succeed()
        ..succeed();
      await Future.wait([openA, openB]);
    });

    test('Unread keeps a just-opened card until the chip changes', () async {
      view().selectFilter(NoticeFilter.unread);
      expect(visibleIds(), ['a', 'b']);

      final open = view().toggle('a');
      repository.succeed();
      await open;
      await flush();
      expect(visibleIds(), ['a', 'b']);

      view().selectFilter(NoticeFilter.all);
      view().selectFilter(NoticeFilter.unread);
      expect(visibleIds(), ['b']);
    });

    test('a category chip shows only that category', () async {
      repository.notices = [
        testNotice('x', category: NoticeCategory.exams),
        testNotice('y', category: NoticeCategory.classes),
        testNotice('z', category: NoticeCategory.exams, isRead: true),
      ];
      await controller().refresh();

      view().selectFilter(NoticeFilter.exams);
      expect(visibleIds(), ['x', 'z']);

      view().selectFilter(NoticeFilter.classes);
      expect(visibleIds(), ['y']);

      view().selectFilter(NoticeFilter.general);
      expect(visibleIds(), isEmpty);
    });

    test('mark all read empties the Unread list', () async {
      view().selectFilter(NoticeFilter.unread);
      final open = view().toggle('a');
      repository.succeed();
      await open;

      final markAll = view().markAllRead();
      repository.succeed();
      await markAll;

      expect(visibleIds(), isEmpty);
    });
  });
}
