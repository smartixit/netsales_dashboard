import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/widgets/charts/src/theme/charts_theme.dart';
import 'package:netsales_dashboard/widgets/dashboard_metrics/src/theme/dashboard_metrics_theme.dart';

/// Adds the existing dashboard chart and KPI theme extensions to the
/// application's Flutter Material theme.
///
/// Forui's [FThemeData.toApproximateMaterialTheme] returns the separate
/// material_ui ThemeData type. Keep that bridge isolated in the Forui subtree;
/// the legacy dashboard widgets continue to read Flutter's ThemeData.
abstract final class NetSalesDashboardThemeAdapter {
  NetSalesDashboardThemeAdapter._();

  static ThemeData withDashboardExtensions({
    required ThemeData base,
    required AppColors colors,
  }) {
    final muted = colors.onSurfaceVariant;
    final outline = colors.outlineVariant;
    final shadow = base.brightness == Brightness.dark
        ? Colors.black.withValues(alpha: 0.22)
        : Colors.black.withValues(alpha: 0.035);

    final dashboardMetrics = DashboardMetricsTheme(
      primary: colors.primary,
      success: colors.success,
      warning: colors.warning,
      danger: colors.error,
      info: colors.info,
      neutral: muted,
      cardBackground: colors.surfaceContainerLow,
      cardBorder: outline,
      mutedForeground: muted,
      cardRadius: 14,
      cardPadding: 18,
      iconRadius: 9,
      gridSpacing: 16,
      cardShadows: [
        BoxShadow(
          color: shadow,
          blurRadius: 18,
          offset: const Offset(0, 5),
        ),
      ],
    );

    final charts = ChartsTheme(
      primary: colors.primary,
      text: colors.onSurface,
      mutedText: muted,
      surface: colors.background,
      cardSurface: colors.surfaceContainerLow,
      border: outline,
      gridLine: outline.withValues(alpha: 0.38),
      tooltipSurface: colors.inverseSurface,
      tooltipText: colors.onInverseSurface,
      palette: [
        colors.primary,
        colors.info,
        colors.success,
        colors.warning,
        colors.secondary,
        colors.error,
      ],
      success: colors.success,
      warning: colors.warning,
      danger: colors.error,
      cardRadius: 14,
      cardPadding: 18,
      cardElevation: [
        BoxShadow(
          color: shadow,
          blurRadius: 18,
          offset: const Offset(0, 5),
        ),
      ],
      axisLabelSize: 11,
      titleSize: 15,
    );

    return base.copyWith(
      extensions: [
        ...base.extensions.values,
        dashboardMetrics,
        charts,
      ],
    );
  }
}
