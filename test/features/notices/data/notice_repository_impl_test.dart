import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/debug/debug_switches.dart';
import 'package:notice_101/core/network/mock/mock_notice_interceptor.dart';
import 'package:notice_101/core/network/mock/mock_server.dart';
import 'package:notice_101/features/notices/data/datasources/notice_local_data_source.dart';
import 'package:notice_101/features/notices/data/datasources/notice_remote_data_source.dart';
import 'package:notice_101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice_101/features/notices/domain/entities/notice.dart';
import 'package:notice_101/features/notices/domain/failures/failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The whole data stack as the app builds it (real JSON file, real interceptor, real storage),
/// with no delay and a fixed clock: 10 Dec 2026, 12:00 local time.
class _App {
  _App(this.prefs) {
    dio.interceptors.add(
      MockNoticeInterceptor(
        server: server,
        switches: switches,
        isOnline: () async => online,
      ),
    );
    repository = NoticeRepositoryImpl(
      remote: NoticeRemoteDataSource(dio),
      local: NoticeLocalDataSource(prefs),
    );
  }

  static final now = DateTime(2026, 12, 10, 12);

  final SharedPreferences prefs;
  final server = MockServer(
    loadJson: () => File('assets/mock/notices.json').readAsString(),
    now: () => now,
  );
  final switches = DebugSwitches()..delay = Duration.zero;
  final dio = Dio(BaseOptions(baseUrl: 'https://api.notice101.invalid'));
  bool online = true;
  late final NoticeRepositoryImpl repository;
}

Notice _byId(List<Notice> notices, String id) =>
    notices.singleWhere((notice) => notice.id == id);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late _App app;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    app = _App(prefs);
  });

  group('getNotices', () {
    test('loads all 12 notices, newest first, with the server time', () async {
      final feed = await app.repository.getNotices();

      expect(feed.notices, hasLength(12));
      expect(feed.serverTime.toLocal(), _App.now);
      final dates = feed.notices.map((notice) => notice.publishedAt).toList();
      expect(dates, [...dates]..sort((a, b) => b.compareTo(a)));
      expect(feed.notices.where((notice) => !notice.isRead), hasLength(6));
    });

    test('dates: today at that time, or yesterday if still ahead', () async {
      final feed = await app.repository.getNotices();

      expect(
        _byId(feed.notices, 'n_001').publishedAt.toLocal(),
        DateTime(2026, 12, 10, 9, 45),
      );
      // 16:00:01 is after "now" (12:00), so it was yesterday.
      expect(
        _byId(feed.notices, 'n_003').publishedAt.toLocal(),
        DateTime(2026, 12, 9, 16, 0, 1),
      );
    });

    test('maps the API fields to the entity', () async {
      final notice = _byId(
        (await app.repository.getNotices()).notices,
        'n_006',
      );

      expect(notice.title.of('bn'), 'পরীক্ষার রুটিন প্রকাশিত');
      expect(notice.link, isNotNull);
    });
  });

  group('markAsRead', () {
    test('the next load returns it read, and the phone remembers it', () async {
      await app.repository.getNotices();
      await app.repository.markAsRead('n_001');

      final feed = await app.repository.getNotices();
      expect(_byId(feed.notices, 'n_001').isRead, isTrue);
      expect(NoticeLocalDataSource(prefs).readIds(), {'n_001'});
    });

    test('stays read after a restart (new mock server, same phone)', () async {
      await app.repository.markAsRead('n_001');

      final restarted = _App(prefs);
      final feed = await restarted.repository.getNotices();

      expect(_byId(feed.notices, 'n_001').isRead, isTrue);
      expect(_byId(feed.notices, 'n_003').isRead, isFalse);
    });
  });

  group('markAsUnread', () {
    test('the next load returns it unread', () async {
      await app.repository.markAsRead('n_001');
      await app.repository.markAsUnread('n_001');

      final feed = await app.repository.getNotices();
      expect(_byId(feed.notices, 'n_001').isRead, isFalse);
    });

    test('stays unread after a restart, even if the file says read', () async {
      // n_002 is read in the mock JSON file.
      await app.repository.markAsUnread('n_002');

      final restarted = _App(prefs);
      final feed = await restarted.repository.getNotices();
      expect(_byId(feed.notices, 'n_002').isRead, isFalse);
    });

    test('reading it again wins over the earlier unread', () async {
      await app.repository.markAsUnread('n_002');
      await app.repository.markAsRead('n_002');

      final restarted = _App(prefs);
      final feed = await restarted.repository.getNotices();
      expect(_byId(feed.notices, 'n_002').isRead, isTrue);
    });
  });

  group('markAllAsRead', () {
    test(
      'returns how many were unread, and they stay read after a restart',
      () async {
        await app.repository.getNotices();

        expect(await app.repository.markAllAsRead(), 6);

        final restarted = _App(prefs);
        final feed = await restarted.repository.getNotices();
        expect(feed.notices.every((notice) => notice.isRead), isTrue);
      },
    );
  });

  group('debug switches and errors', () {
    test('"fail next load" fails once, then loads again', () async {
      app.switches.failNextLoad = true;

      await expectLater(app.repository.getNotices(), throwsA(Failure.server));
      expect(app.switches.failNextLoad, isFalse);
      expect((await app.repository.getNotices()).notices, hasLength(12));
    });

    test('"fail next save" fails once and saves nothing', () async {
      app.switches.failNextSave = true;

      await expectLater(
        app.repository.markAsRead('n_001'),
        throwsA(Failure.server),
      );
      expect(NoticeLocalDataSource(prefs).readIds(), isEmpty);
      final feed = await app.repository.getNotices();
      expect(_byId(feed.notices, 'n_001').isRead, isFalse);

      await app.repository.markAsRead('n_001');
      expect(NoticeLocalDataSource(prefs).readIds(), {'n_001'});
    });

    test('offline is a network failure', () async {
      app.online = false;

      await expectLater(app.repository.getNotices(), throwsA(Failure.network));
    });

    test('"empty response" returns no notices', () async {
      app.switches.emptyResponse = true;

      expect((await app.repository.getNotices()).notices, isEmpty);
    });

    test('an unknown id is a server failure', () async {
      await expectLater(
        app.repository.markAsRead('n_999'),
        throwsA(Failure.server),
      );
    });
  });

  test('the mock API also answers ?filter=unread', () async {
    final response = await app.dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: {'filter': 'unread'},
    );

    final notices = response.data!['notices'] as List<dynamic>;
    expect(notices, hasLength(6));
  });
}
