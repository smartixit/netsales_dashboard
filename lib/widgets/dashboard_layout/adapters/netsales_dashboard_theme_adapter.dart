import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:netsales_dashboard/core/themes/forui_themes.dart';
import 'package:netsales_dashboard/widgets/charts/src/theme/charts_theme.dart';
import 'package:netsales_dashboard/widgets/dashboard_metrics/src/theme/dashboard_metrics_theme.dart';

/// Bridges Forui's desktop theme into the Material theme extensions used by
/// NetSales' existing KPI and chart design systems.
abstract final class NetSalesDashboardThemeAdapter {
  NetSalesDashboardThemeAdapter._();

  static ThemeData toMaterialTheme(FThemeData theme) {
    final colors = theme.colors;
    final semantic = colors.netSales;
    final outline = colors.border;
    final muted = colors.mutedForeground;
    final shadow = colors.brightness == Brightness.dark
        ? Colors.black.withValues(alpha: 0.22)
        : Colors.black.withValues(alpha: 0.035);

    final dashboardMetrics = DashboardMetricsTheme(
      primary: colors.primary,
      success: semantic.success,
      warning: semantic.warning,
      danger: colors.destructive,
      info: semantic.info,
      neutral: muted,
      cardBackground: colors.card,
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
      text: colors.foreground,
      mutedText: muted,
      surface: colors.background,
      cardSurface: colors.card,
      border: outline,
      gridLine: outline.withValues(alpha: 0.38),
      tooltipSurface: colors.foreground,
      tooltipText: colors.background,
      palette: [
        colors.primary,
        semantic.info,
        semantic.success,
        semantic.warning,
        colors.secondary,
        colors.destructive,
      ],
      success: semantic.success,
      warning: semantic.warning,
      danger: colors.destructive,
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

    return theme.toApproximateMaterialTheme().copyWith(
      extensions: [
        ...theme.toApproximateMaterialTheme().extensions,
        dashboardMetrics,
        charts,
      ],
    );
  }
}
