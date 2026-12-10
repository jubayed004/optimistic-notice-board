import 'package:flutter_riverpod/misc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/storage/shared_preferences_provider.dart';
import '../features/notices/data/repositories/notice_repository_impl.dart';
import '../features/notices/domain/repositories/notice_repository.dart';

/// Where the app's parts are joined together: the only place that knows which class stands
/// behind each contract. `main.dart` and the widget tests both use it.
List<Override> appOverrides(SharedPreferences prefs) => [
  sharedPreferencesProvider.overrideWithValue(prefs),
  noticeRepositoryProvider.overrideWith(
    (ref) => ref.watch(noticeRepositoryImplProvider),
  ),
];
