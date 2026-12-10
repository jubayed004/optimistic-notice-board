import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_101/core/theme/app_colors.dart';
import 'package:notice_101/core/theme/app_theme.dart';

/// WCAG contrast ratio between two colours (1 : 1 to 21 : 1).
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('both themes carry AppColors, so context.colors always works', () {
    expect(AppTheme.light.extension<AppColors>(), AppColors.light);
    expect(AppTheme.dark.extension<AppColors>(), AppColors.dark);
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.dark.brightness, Brightness.dark);
  });

  for (final (name, c) in [
    ('light', AppColors.light),
    ('dark', AppColors.dark),
  ]) {
    test('$name: every text colour reaches 4.5 : 1 on its background', () {
      final pairs = {
        'ink on surface': (c.ink, c.surface),
        'ink on background': (c.ink, c.background),
        'muted text on surface': (c.inkMuted, c.surface),
        'primary text on surface': (c.primary, c.surface),
        'primary text on soft tint': (c.primary, c.primarySoft),
        'text on a primary button': (c.onPrimary, c.primary),
        'error text on surface': (c.errorText, c.surface),
        'snackbar text': (c.snackbarForeground, c.snackbarBackground),
        'snackbar action': (c.snackbarAction, c.snackbarBackground),
      };
      pairs.forEach((label, pair) {
        expect(
          _contrast(pair.$1, pair.$2),
          greaterThanOrEqualTo(4.5),
          reason: label,
        );
      });
    });

    // Icons and shapes that carry meaning (WCAG 1.4.11, non-text contrast).
    test('$name: icons and the unread marks reach 3 : 1', () {
      final pairs = {
        'unread icon on its tile': (c.brand, c.primarySoft),
        'read icon on its tile': (c.inkMuted, c.background),
        'accent bar and dot on a card': (c.brand, c.surface),
        'error icon on its circle': (c.error, c.errorSoft),
        'unread count badge': (c.primary, c.surface),
      };
      pairs.forEach((label, pair) {
        expect(
          _contrast(pair.$1, pair.$2),
          greaterThanOrEqualTo(3),
          reason: label,
        );
      });
    });
  }
}
