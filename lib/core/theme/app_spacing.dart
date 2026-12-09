/// The only gaps and paddings the app uses: a 4-point scale.
///
/// Write `AppSpacing.lg`, never `16`, so every screen keeps the same rhythm.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Corner radii, from small (chips) to large (sheets).
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
}
