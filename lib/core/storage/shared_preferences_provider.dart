import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'shared_preferences_provider.g.dart';

/// The phone's key-value storage.
///
/// Opening it is async, but reading it should not be, so `main.dart` opens it once before the
/// app starts and puts it in with `overrideWithValue`.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError(
    'Opened in main.dart and passed in with overrideWithValue.',
  );
}
