import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/storage/shared_preferences_provider.dart';

part 'notice_local_data_source.g.dart';

/// Remembers on the phone which notices were read, so they stay read after an app restart.
class NoticeLocalDataSource {
  NoticeLocalDataSource(this._prefs);

  static const _key = 'notices.read_ids';

  final SharedPreferences _prefs;

  Set<String> readIds() => (_prefs.getStringList(_key) ?? const []).toSet();

  Future<void> saveRead(Iterable<String> ids) async {
    await _prefs.setStringList(_key, {...readIds(), ...ids}.toList());
  }
}

@Riverpod(keepAlive: true)
NoticeLocalDataSource noticeLocalDataSource(Ref ref) {
  return NoticeLocalDataSource(ref.watch(sharedPreferencesProvider));
}
