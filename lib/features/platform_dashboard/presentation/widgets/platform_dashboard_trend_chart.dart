import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/formatters/platform_dashboard_date_formatter.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_trend_metric.dart';
import 'package:netsales_dashboard/widgets/buttons/custom_button.dart';
import 'package:netsales_dashboard/widgets/charts/charting.dart';
import 'package:netsales_dashboard/widgets/indicators/custom_segmented_bar.dart';

class PlatformDashboardTrendChart extends StatelessWidget {
  const PlatformDashboardTrendChart({
    super.key,
    required this.definition,
    required this.chartController,
    required this.chartBoundaryKey,
    required this.showDataTable,
    required this.onToggleDataTable,
    required this.onExportPng,
    required this.onExportPdf,
    required this.onExportCsv,
    required this.onSharePng,
    required this.onSharePdf,
    required this.onShareCsv,
    required this.exportMessage,
    required this.exportError,
    required this.availableMetrics,
    required this.selectedMetric,
    required this.onMetricChanged,
    required this.latestPoint,
    required this.peakPoint,
    required this.selectedPoint,
    required this.onPointTap,
    required this.onClearSelectedPoint,
  });

  final ChartDefinition definition;
  final ChartController chartController;
  final GlobalKey chartBoundaryKey;
  final bool showDataTable;
  final VoidCallback onToggleDataTable;
  final VoidCallback? onExportPng;
  final VoidCallback? onExportPdf;
  final VoidCallback? onExportCsv;
  final VoidCallback? onSharePng;
  final VoidCallback? onSharePdf;
  final VoidCallback? onShareCsv;
  final String? exportMessage;
  final String? exportError;
  final List<PlatformDashboardTrendMetric> availableMetrics;
  final PlatformDashboardTrendMetric selectedMetric;
  final ValueChanged<PlatformDashboardTrendMetric> onMetricChanged;
  final PlatformTrendPointEntity? latestPoint;
  final PlatformTrendPointEntity? peakPoint;
  final ChartPointInteraction? selectedPoint;
  final ValueChanged<ChartPointInteraction> onPointTap;
  final VoidCallback onClearSelectedPoint;

  String get _metricLabel => switch (selectedMetric) {
    PlatformDashboardTrendMetric.subscriptions => 'الاشتراكات الجديدة',
    PlatformDashboardTrendMetric.operationalActivity => 'النشاط التشغيلي',
  };

  String get _metricUnit => switch (selectedMetric) {
    PlatformDashboardTrendMetric.subscriptions => 'اشتراك',
    PlatformDashboardTrendMetric.operationalActivity => 'نشاط',
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final metricIndex = availableMetrics.indexOf(selectedMetric);
    final accent = selectedMetric == PlatformDashboardTrendMetric.subscriptions
        ? colors.primary
        : colors.info;
    final visualDefinition = definition.copyWith(
      series: [
        for (final item in definition.series)
          ChartSeries(
            id: item.id,
            name: item.name,
            type: item.type,
            data: item.data,
            liveDataSource: item.liveDataSource,
            color: accent,
            seriesWidth: item.seriesWidth,
            strokeWidth: item.strokeWidth,
            opacity: item.opacity,
            isVisible: item.isVisible,
            isVisibleInLegend: item.isVisibleInLegend,
            stackGroup: item.stackGroup,
            xAxisName: item.xAxisName,
            yAxisName: item.yAxisName,
            binInterval: item.binInterval,
            trendlines: item.trendlines,
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'التحليل الزمني',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'استكشف تطور المؤشرات عبر الفترة المحددة.',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: AppTypography.caption.fontSize,
                    ),
                  ),
                ],
              ),
            ),
            if (visualDefinition.hasData)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.touch_app_rounded, size: 13, color: colors.primary),
                    const SizedBox(width: 5),
                    Text(
                      'تفاعلي',
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: AppTypography.caption.fontSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (availableMetrics.length > 1) ...[
          const SizedBox(height: 13),
          CustomSegmentedBar(
            selectedIndex: metricIndex < 0 ? 0 : metricIndex,
            onSegmentChanged: (index) {
              if (index < availableMetrics.length) {
                onMetricChanged(availableMetrics[index]);
              }
            },
            compact: true,
            items: [
              for (final metric in availableMetrics)
                CustomSegmentItem(
                  label: switch (metric) {
                    PlatformDashboardTrendMetric.subscriptions =>
                      'اشتراكات جديدة',
                    PlatformDashboardTrendMetric.operationalActivity =>
                      'النشاط التشغيلي',
                  },
                  icon: switch (metric) {
                    PlatformDashboardTrendMetric.subscriptions =>
                      Icons.trending_up_rounded,
                    PlatformDashboardTrendMetric.operationalActivity =>
                      Icons.monitor_heart_outlined,
                  },
                ),
            ],
          ),
        ],
        if (latestPoint != null && peakPoint != null) ...[
          const SizedBox(height: 13),
          _TrendInsightStrip(
            latestPoint: latestPoint!,
            peakPoint: peakPoint!,
            pointCount: visualDefinition.series.isEmpty
                ? 0
                : visualDefinition.series.first.dataSource.length,
            unit: _metricUnit,
          ),
        ],
        const SizedBox(height: 14),
        ChartCard(
          title: _metricLabel,
          description:
              'انقر على نقطة لقراءة قيمتها. يمكنك التكبير أفقيًا أو تحويل العرض إلى جدول بيانات.',
          height: 360,
          state: visualDefinition.state,
          stateMessage: visualDefinition.stateMessage,
          stateDetails: visualDefinition.stateDetails,
          series: visualDefinition.series,
          chart: ChartRenderer(
            definition: visualDefinition,
            controller: chartController,
            onPointTap: onPointTap,
          ),
          chartController: showDataTable || !visualDefinition.hasData
              ? null
              : chartController,
          chartBoundaryKey: chartBoundaryKey,
          showDataTable: showDataTable,
          onToggleDataTable: visualDefinition.hasData
              ? onToggleDataTable
              : null,
          onExportPng: onExportPng,
          onExportPdf: onExportPdf,
          onExportCsv: onExportCsv,
          onSharePng: onSharePng,
          onSharePdf: onSharePdf,
          onShareCsv: onShareCsv,
          footer: _chartFooter(context),
        ),
        if (selectedPoint != null) ...[
          const SizedBox(height: 10),
          _SelectedTrendPoint(
            interaction: selectedPoint!,
            unit: _metricUnit,
            onClose: onClearSelectedPoint,
          ),
        ],
      ],
    );
  }

  Widget? _chartFooter(BuildContext context) {
    if (exportError != null) {
      return Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: context.colors.errorContainer.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, size: 16, color: context.colors.error),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                exportError!,
                style: TextStyle(color: context.colors.onSurface, fontSize: 11),
              ),
            ),
          ],
        ),
      );
    }
    if (exportMessage == null) return null;
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: context.colors.successContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline_rounded, size: 16, color: context.colors.success),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              exportMessage!,
              style: TextStyle(color: context.colors.onSurface, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendInsightStrip extends StatelessWidget {
  const _TrendInsightStrip({
    required this.latestPoint,
    required this.peakPoint,
    required this.pointCount,
    required this.unit,
  });

  final PlatformTrendPointEntity latestPoint;
  final PlatformTrendPointEntity peakPoint;
  final int pointCount;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 640;
        final width = compact
            ? constraints.maxWidth
            : (constraints.maxWidth - 20) / 3;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            SizedBox(
              width: width,
              child: _TrendInsightCard(
                icon: Icons.schedule_rounded,
                label: 'أحدث قراءة',
                value: '${latestPoint.value} $unit',
                detail: PlatformDashboardDateFormatter.format(latestPoint.label),
              ),
            ),
            SizedBox(
              width: width,
              child: _TrendInsightCard(
                icon: Icons.emoji_events_outlined,
                label: 'أعلى قراءة',
                value: '${peakPoint.value} $unit',
                detail: PlatformDashboardDateFormatter.format(peakPoint.label),
              ),
            ),
            SizedBox(
              width: width,
              child: _TrendInsightCard(
                icon: Icons.data_usage_rounded,
                label: 'نقاط البيانات',
                value: pointCount.toString(),
                detail: 'ضمن الفترة المعروضة',
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TrendInsightCard extends StatelessWidget {
  const _TrendInsightCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
  });

  final IconData icon;
  final String label;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: 82),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.62),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 31,
            height: 31,
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 15, color: colors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: AppTypography.caption.fontSize,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: colors.onSurfaceVariant, fontSize: 9),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedTrendPoint extends StatelessWidget {
  const _SelectedTrendPoint({
    required this.interaction,
    required this.unit,
    required this.onClose,
  });

  final ChartPointInteraction interaction;
  final String unit;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final label = PlatformDashboardDateFormatter.format(
      interaction.point.label ?? interaction.point.x?.toString(),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.ads_click_rounded, size: 17, color: colors.primary),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              '$label  •  ${interaction.point.y ?? '—'} $unit',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: AppTypography.caption.fontSize,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          CustomButton.icon(
            icon: Icons.close_rounded,
            tooltip: 'إلغاء التحديد',
            size: AppButtonSize.small,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
