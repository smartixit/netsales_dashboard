import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/themes/app_breakpoints.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/core/themes/forui_themes.dart';

void main() {
  group('AppForuiThemes', () {
    test('light desktop theme uses the NetSales light palette and IBM font', () {
      final theme = AppForuiThemes.lightDesktop;

      expect(theme.touch, isFalse);
      expect(theme.colors.brightness, Brightness.light);
      expect(theme.colors.background, AppColors.lightColors.background);
      expect(theme.colors.foreground, AppColors.lightColors.onSurface);
      expect(theme.colors.primary, AppColors.lightColors.primary);
      expect(theme.colors.primaryForeground, AppColors.lightColors.onPrimary);
      expect(theme.colors.card, AppColors.lightColors.surfaceContainerLow);
      expect(theme.colors.netSales.success, AppColors.lightColors.success);
      expect(theme.colors.netSales.warning, AppColors.lightColors.warning);
      expect(theme.colors.netSales.info, AppColors.lightColors.info);
      expect(theme.typography.body.fontFamily, AppTypography.fontFamily);
      expect(theme.typography.display.fontFamily, AppTypography.fontFamily);
    });

    test('dark desktop theme uses the NetSales dark palette', () {
      final theme = AppForuiThemes.darkDesktop;

      expect(theme.touch, isFalse);
      expect(theme.colors.brightness, Brightness.dark);
      expect(theme.colors.background, AppColors.darkColors.background);
      expect(theme.colors.foreground, AppColors.darkColors.onSurface);
      expect(theme.colors.primary, AppColors.darkColors.primary);
      expect(theme.colors.primaryForeground, AppColors.darkColors.onPrimary);
      expect(theme.colors.netSales.success, AppColors.darkColors.success);
      expect(theme.colors.netSales.warning, AppColors.darkColors.warning);
      expect(theme.colors.netSales.info, AppColors.darkColors.info);
      expect(theme.typography.body.fontFamily, AppTypography.fontFamily);
    });

    test('Forui breakpoints match the dashboard responsive thresholds', () {
      final breakpoints = AppForuiThemes.lightDesktop.breakpoints;

      expect(breakpoints.sm, AppBreakpoints.mobileMax);
      expect(breakpoints.md, AppBreakpoints.tabletMax);
      expect(breakpoints.lg, AppBreakpoints.desktopMax);
      expect(breakpoints.xl, AppBreakpoints.desktopLargeMax);
    });

    test('Forui style preserves NetSales radius and page padding tokens', () {
      final style = AppForuiThemes.lightDesktop.style;

      expect(style.borderRadius.sm, BorderRadius.circular(AppRadius.sm));
      expect(style.borderRadius.md, BorderRadius.circular(AppRadius.md));
      expect(style.borderRadius.lg, BorderRadius.circular(AppRadius.lg));
      expect(
        style.pagePadding,
        const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      );
    });

    test('brightness resolution returns cached desktop themes', () {
      expect(
        AppForuiThemes.resolve(Brightness.light),
        same(AppForuiThemes.lightDesktop),
      );
      expect(
        AppForuiThemes.resolve(Brightness.dark),
        same(AppForuiThemes.darkDesktop),
      );
    });
  });
}
