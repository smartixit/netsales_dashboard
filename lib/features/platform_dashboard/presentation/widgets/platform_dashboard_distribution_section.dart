import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/widgets/buttons/custom_button.dart';
import 'package:netsales_dashboard/widgets/charts/charting.dart';

class PlatformDashboardDistributionSection extends StatelessWidget {
  const PlatformDashboardDistributionSection({
    super.key,
    required this.definition,
    required this.chartController,
    required this.showDataTable,
    required this.onToggleDataTable,
    required this.selectedPoint,
    required this.onPointTap,
    required this.onClearSelectedPoint,
  });

  final ChartDefinition definition;
  final ChartController chartController;
  final bool showDataTable;
  final VoidCallback onToggleDataTable;
  final ChartPointInteraction? selectedPoint;
  final ValueChanged<ChartPointInteraction> onPointTap;
  final VoidCallback onClearSelectedPoint;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final series = [
      for (var index = 0; index < definition.series.length; index++)
        _withStatusColor(
          definition.series[index],
          _statusColor(definition.series[index].id, colors, index),
        ),
    ];
    final visualDefinition = definition.copyWith(series: series);

    return ChartCard(
      title: 'توزيع حالات الشبكات ونقاط البيع',
      description:
          'قارن مزيج الحالات بين نوعي الكيانات. اختر عناصر وسيلة الإيضاح لإظهارها أو إخفائها، أو انقر على عمود لقراءة قيمته.',
      height: 300,
      state: visualDefinition.state,
      stateMessage: visualDefinition.stateMessage,
      stateDetails: visualDefinition.stateDetails,
      series: visualDefinition.series,
      chart: ChartRenderer(
        definition: visualDefinition,
        controller: chartController,
        onPointTap: onPointTap,
      ),
      chartController: showDataTable ? null : chartController,
      showDataTable: showDataTable,
      onToggleDataTable: onToggleDataTable,
      footer: selectedPoint == null
          ? null
          : _SelectedDistributionPoint(
              interaction: selectedPoint!,
              onClose: onClearSelectedPoint,
            ),
    );
  }

  static Color _statusColor(
    String status,
    AppColors colors,
    int index,
  ) {
    final key = status.toLowerCase().replaceAll('-', '_');
    return switch (key) {
      'active' => colors.success,
      'pending' || 'incomplete' || 'past_due' => colors.warning,
      'trialing' => colors.info,
      'inactive' || 'expired' => colors.onSurfaceVariant,
      'suspended' => colors.amberAccent,
      'rejected' || 'banned' => colors.error,
      _ => <Color>[
        colors.primary,
        colors.secondary,
        colors.info,
        colors.purpleAccent,
        colors.amberAccent,
        colors.roseAccent,
      ][index % 6],
    };
  }

  static ChartSeries _withStatusColor(ChartSeries series, Color color) =>
      ChartSeries(
        id: series.id,
        name: series.name,
        type: series.type,
        data: series.data,
        liveDataSource: series.liveDataSource,
        color: color,
        seriesWidth: series.seriesWidth,
        strokeWidth: series.strokeWidth,
        opacity: series.opacity,
        isVisible: series.isVisible,
        isVisibleInLegend: series.isVisibleInLegend,
        stackGroup: series.stackGroup,
        xAxisName: series.xAxisName,
        yAxisName: series.yAxisName,
        binInterval: series.binInterval,
        trendlines: series.trendlines,
      );
}

class _SelectedDistributionPoint extends StatelessWidget {
  const _SelectedDistributionPoint({
    required this.interaction,
    required this.onClose,
  });

  final ChartPointInteraction interaction;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: colors.info.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.insights_rounded, color: colors.info, size: 17),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${interaction.seriesName} • ${interaction.point.x ?? '—'}: ${interaction.point.y ?? '—'}',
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
