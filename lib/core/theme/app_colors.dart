import 'package:material_ui/material_ui.dart';

/// Every colour the app uses, in one place, for light and dark.
///
/// Widgets read these through `context.colors` and never write a hex value themselves,
/// so changing the palette here changes every screen.
///
/// The brief's brand colour `#0891B2` is kept for shapes (accent bar, unread dot, icon tiles).
/// As text on white it only reaches 3.7 : 1, under the 4.5 : 1 that small text needs, so text and
/// buttons use [primary], a darker shade of the same cyan (5.4 : 1).
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brand,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.ink,
    required this.inkMuted,
    required this.background,
    required this.surface,
    required this.border,
    required this.error,
    required this.errorText,
    required this.errorSoft,
    required this.skeleton,
    required this.snackbarBackground,
    required this.snackbarForeground,
    required this.snackbarAction,
  });

  /// Brand cyan for shapes: accent bar, unread dot, icon tiles.
  final Color brand;

  /// Cyan for text and buttons, dark enough to read on [surface].
  final Color primary;

  /// Text or icons placed on a [primary] fill.
  final Color onPrimary;

  /// Soft tint behind icons and selected chips.
  final Color primarySoft;

  /// Main text.
  final Color ink;

  /// Secondary text: times, categories, hints.
  final Color inkMuted;

  /// Screen background.
  final Color background;

  /// Cards and sheets.
  final Color surface;

  /// Card outlines and dividers.
  final Color border;

  /// Error icons and shapes.
  final Color error;

  /// Error text, dark enough to read on [surface].
  final Color errorText;

  /// Soft tint behind error icons.
  final Color errorSoft;

  /// Skeleton placeholders while loading.
  final Color skeleton;

  final Color snackbarBackground;
  final Color snackbarForeground;
  final Color snackbarAction;

  static const light = AppColors(
    brand: Color(0xFF0891B2),
    primary: Color(0xFF0E7490),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFE6F6FA),
    ink: Color(0xFF0F2530),
    inkMuted: Color(0xFF4A6470),
    background: Color(0xFFF5F9FA),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFDCE7EB),
    error: Color(0xFFE5484D),
    errorText: Color(0xFFC93035),
    errorSoft: Color(0xFFFDECEC),
    skeleton: Color(0xFFE3ECEF),
    snackbarBackground: Color(0xFF0F2530),
    snackbarForeground: Color(0xFFFFFFFF),
    snackbarAction: Color(0xFF67D3EC),
  );

  static const dark = AppColors(
    brand: Color(0xFF22B8DB),
    primary: Color(0xFF22B8DB),
    onPrimary: Color(0xFF0B1A21),
    primarySoft: Color(0xFF0E3A47),
    ink: Color(0xFFE6F1F4),
    inkMuted: Color(0xFF9DB4BC),
    background: Color(0xFF0B1A21),
    surface: Color(0xFF12252E),
    border: Color(0xFF22404B),
    error: Color(0xFFFF7A7E),
    errorText: Color(0xFFFF7A7E),
    errorSoft: Color(0xFF3A1B1E),
    skeleton: Color(0xFF1C3540),
    snackbarBackground: Color(0xFFE6F1F4),
    snackbarForeground: Color(0xFF0F2530),
    snackbarAction: Color(0xFF0E7490),
  );

  @override
  AppColors copyWith({
    Color? brand,
    Color? primary,
    Color? onPrimary,
    Color? primarySoft,
    Color? ink,
    Color? inkMuted,
    Color? background,
    Color? surface,
    Color? border,
    Color? error,
    Color? errorText,
    Color? errorSoft,
    Color? skeleton,
    Color? snackbarBackground,
    Color? snackbarForeground,
    Color? snackbarAction,
  }) {
    return AppColors(
      brand: brand ?? this.brand,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primarySoft: primarySoft ?? this.primarySoft,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      error: error ?? this.error,
      errorText: errorText ?? this.errorText,
      errorSoft: errorSoft ?? this.errorSoft,
      skeleton: skeleton ?? this.skeleton,
      snackbarBackground: snackbarBackground ?? this.snackbarBackground,
      snackbarForeground: snackbarForeground ?? this.snackbarForeground,
      snackbarAction: snackbarAction ?? this.snackbarAction,
    );
  }

  /// Blends two palettes, so switching light ↔ dark fades instead of jumping.
  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      brand: mix(brand, other.brand),
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      primarySoft: mix(primarySoft, other.primarySoft),
      ink: mix(ink, other.ink),
      inkMuted: mix(inkMuted, other.inkMuted),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      border: mix(border, other.border),
      error: mix(error, other.error),
      errorText: mix(errorText, other.errorText),
      errorSoft: mix(errorSoft, other.errorSoft),
      skeleton: mix(skeleton, other.skeleton),
      snackbarBackground: mix(snackbarBackground, other.snackbarBackground),
      snackbarForeground: mix(snackbarForeground, other.snackbarForeground),
      snackbarAction: mix(snackbarAction, other.snackbarAction),
    );
  }
}

/// `context.colors.ink` instead of `Theme.of(context).extension<AppColors>()!.ink`.
extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
