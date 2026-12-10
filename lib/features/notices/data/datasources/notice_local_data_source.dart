import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/storage/shared_preferences_provider.dart';

part 'notice_local_data_source.g.dart';

/// Remembers on the phone what the user marked read or unread, so it survives an app restart
/// (when the mock server starts again from its JSON file).
///
/// An id is in at most one of the two sets: the latest choice wins.
class NoticeLocalDataSource {
  NoticeLocalDataSource(this._prefs);

  static const _readKey = 'notices.read_ids';
  static const _unreadKey = 'notices.unread_ids';

  final SharedPreferences _prefs;

  Set<String> readIds() => _get(_readKey);

  /// Notices marked unread by a swipe; they override a "read" in the server's file.
  Set<String> unreadIds() => _get(_unreadKey);

  Future<void> saveRead(Iterable<String> ids) async {
    await _set(_readKey, {...readIds(), ...ids});
    await _set(_unreadKey, unreadIds().difference(ids.toSet()));
  }

  Future<void> saveUnread(Iterable<String> ids) async {
    await _set(_unreadKey, {...unreadIds(), ...ids});
    await _set(_readKey, readIds().difference(ids.toSet()));
  }

  Set<String> _get(String key) =>
      (_prefs.getStringList(key) ?? const []).toSet();

  Future<void> _set(String key, Set<String> ids) =>
      _prefs.setStringList(key, ids.toList());
}

@Riverpod(keepAlive: true)
NoticeLocalDataSource noticeLocalDataSource(Ref ref) {
  return NoticeLocalDataSource(ref.watch(sharedPreferencesProvider));
}
