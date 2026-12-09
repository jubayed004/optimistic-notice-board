import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_mode_controller.g.dart';

/// Light, dark or follow the phone. Starts by following the phone.
@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  @override
  ThemeMode build() => ThemeMode.system;

  /// Switches to the opposite of what is on screen now.
  ///
  /// [current] is the brightness actually shown, which matters while the mode is still
  /// `system`: on a dark phone the first tap must go to light.
  void toggle(Brightness current) {
    state = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
  }
}
