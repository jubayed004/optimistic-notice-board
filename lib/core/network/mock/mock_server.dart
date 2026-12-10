import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'mock_server.g.dart';

/// A pretend backend: the notices and their read flags, kept in memory.
///
/// After a successful mark-read the next list returns the new state, as the brief asks. An app
/// restart starts a new server from the JSON file again; the repository's local storage is what
/// remembers read notices across restarts.
class MockServer {
  MockServer({required this._loadJson, required this._now});

  final Future<String> Function() _loadJson;
  final DateTime Function() _now;

  /// Read once, on the first request; later requests use the same list.
  Future<List<Map<String, dynamic>>>? _notices;

  /// `GET /notices` (and `?filter=unread`): `{ server_time, notices }`, newest first.
  Future<Map<String, dynamic>> list({bool unreadOnly = false}) async {
    final notices = await _load();
    return {
      'server_time': _now().toUtc().toIso8601String(),
      'notices': [
        for (final notice in notices)
          if (!unreadOnly || notice['is_read'] == false) notice,
      ],
    };
  }

  /// `GET /notices` with nothing in it, for the empty state.
  Map<String, dynamic> emptyList() => {
    'server_time': _now().toUtc().toIso8601String(),
    'notices': <Map<String, dynamic>>[],
  };

  /// `POST /notices/{id}/read`: `{ id, is_read: true }`, or null when there is no such notice.
  Future<Map<String, dynamic>?> markRead(String id) => _setRead(id, true);

  /// `POST /notices/{id}/unread` (ours, for the swipe bonus; the brief's API has no way back):
  /// `{ id, is_read: false }`, or null when there is no such notice.
  Future<Map<String, dynamic>?> markUnread(String id) => _setRead(id, false);

  Future<Map<String, dynamic>?> _setRead(String id, bool isRead) async {
    final notices = await _load();
    for (final notice in notices) {
      if (notice['id'] == id) {
        notice['is_read'] = isRead;
        return {'id': id, 'is_read': isRead};
      }
    }
    return null;
  }

  /// `POST /notices/read-all`: `{ updated }`, how many were unread.
  Future<Map<String, dynamic>> markAllRead() async {
    final notices = await _load();
    var updated = 0;
    for (final notice in notices) {
      if (notice['is_read'] == false) {
        notice['is_read'] = true;
        updated++;
      }
    }
    return {'updated': updated};
  }

  Future<List<Map<String, dynamic>>> _load() => _notices ??= _read();

  Future<List<Map<String, dynamic>>> _read() async {
    final json = jsonDecode(await _loadJson()) as Map<String, dynamic>;
    final notices = [
      for (final notice in json['notices'] as List<dynamic>)
        _withFullDate(notice as Map<String, dynamic>),
    ];
    // Newest first, like a real notice feed.
    notices.sort(
      (a, b) =>
          (b['published_at'] as String).compareTo(a['published_at'] as String),
    );
    return notices;
  }

  /// The file holds only a time of day (`"09:45:00"`, as in the brief) and, for our own notices,
  /// `days_ago`. Turn that into a full UTC date-time: that many days before today at that time.
  /// A time still ahead of us today moves to yesterday, so nothing is published in the future.
  Map<String, dynamic> _withFullDate(Map<String, dynamic> notice) {
    final now = _now();
    final [hour, minute, second] = (notice['published_at'] as String)
        .split(':')
        .map(int.parse)
        .toList();
    final daysAgo = notice['days_ago'] as int? ?? 0;

    var published = DateTime(
      now.year,
      now.month,
      now.day - daysAgo,
      hour,
      minute,
      second,
    );
    if (published.isAfter(now)) {
      published = DateTime(
        published.year,
        published.month,
        published.day - 1,
        hour,
        minute,
        second,
      );
    }

    return {...notice, 'published_at': published.toUtc().toIso8601String()}
      ..remove('days_ago');
  }
}

/// One server for the whole app run, so read flags stay put between requests.
@Riverpod(keepAlive: true)
MockServer mockServer(Ref ref) {
  return MockServer(
    loadJson: () => rootBundle.loadString('assets/mock/notices.json'),
    now: DateTime.now,
  );
}
