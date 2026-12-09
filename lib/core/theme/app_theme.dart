import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Builds the light and dark [ThemeData] from [AppColors].
///
/// Material widgets (buttons, chips, snackbars) read the [ColorScheme];
/// our own widgets read [AppColors] through `context.colors`. Both come from the same palette.
abstract final class AppTheme {
  static ThemeData get light => _build(AppColors.light, Brightness.light);
  static ThemeData get dark => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness brightness) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: c.brand,
          brightness: brightness,
        ).copyWith(
          primary: c.primary,
          onPrimary: c.onPrimary,
          primaryContainer: c.primarySoft,
          onPrimaryContainer: c.ink,
          secondaryContainer: c.primarySoft,
          onSecondaryContainer: c.ink,
          error: c.error,
          surface: c.surface,
          onSurface: c.ink,
          onSurfaceVariant: c.inkMuted,
          outline: c.border,
          outlineVariant: c.border,
          inverseSurface: c.snackbarBackground,
          onInverseSurface: c.snackbarForeground,
          inversePrimary: c.snackbarAction,
        );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      extensions: [c],
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      dividerTheme: DividerThemeData(color: c.border, space: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.snackbarBackground,
        contentTextStyle: TextStyle(color: c.snackbarForeground),
        actionTextColor: c.snackbarAction,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    );
  }
}
