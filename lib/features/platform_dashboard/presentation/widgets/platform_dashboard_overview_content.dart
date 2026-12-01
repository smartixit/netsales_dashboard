import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/widgets/charts/charting.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_attention_view_data.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_period_option.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_activity_section.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_attention_section.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_distribution_section.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_metric_group.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_trend_chart.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_metric_view_data.dart';
import 'package:netsales_dashboard/widgets/data_grid/adapters/net_sales_data_grid_source.dart';

class PlatformDashboardOverviewContent extends StatelessWidget {
  const PlatformDashboardOverviewContent({
    super.key,
    required this.overview,
    required this.entityMetrics,
    required this.financialMetrics,
    required this.attention,
    required this.periodOptions,
    required this.selectedPeriod,
    required this.isRefreshing,
    required this.errorMessage,
    required this.onPeriodChanged,
    required this.onRefresh,
    required this.activitySource,
    required this.canReviewNetworks,
    required this.pendingNetworkCount,
    required this.onOpenNetworkReview,
    required this.trendChartDefinition,
    required this.trendChartController,
    required this.showTrendDataTable,
    required this.onToggleTrendDataTable,
    required this.trendChartBoundaryKey,
    required this.onExportTrendPng,
    required this.onExportTrendPdf,
    required this.onExportTrendCsv,
    required this.onShareTrendPng,
    required this.onShareTrendPdf,
    required this.onShareTrendCsv,
    required this.chartExportMessage,
    required this.chartExportError,
    required this.distributionDefinition,
    required this.distributionChartController,
    required this.showDistributionDataTable,
    required this.onToggleDistributionDataTable,
  });

  final PlatformDashboardOverviewEntity? overview;
  final List<PlatformDashboardMetricViewData> entityMetrics;
  final List<PlatformDashboardMetricViewData> financialMetrics;
  final List<PlatformDashboardAttentionViewData> attention;
  final List<PlatformDashboardPeriodOption> periodOptions;
  final PlatformDashboardPeriod selectedPeriod;
  final bool isRefreshing;
  final String? errorMessage;
  final ValueChanged<PlatformDashboardPeriod> onPeriodChanged;
  final VoidCallback onRefresh;
  final NetSalesDataGridSource<PlatformRecentActivityEntity> activitySource;
  final bool canReviewNetworks;
  final int pendingNetworkCount;
  final VoidCallback onOpenNetworkReview;
  final ChartDefinition trendChartDefinition;
  final ChartController trendChartController;
  final bool showTrendDataTable;
  final VoidCallback onToggleTrendDataTable;
  final GlobalKey trendChartBoundaryKey;
  final VoidCallback? onExportTrendPng;
  final VoidCallback? onExportTrendPdf;
  final VoidCallback? onExportTrendCsv;
  final VoidCallback? onShareTrendPng;
  final VoidCallback? onShareTrendPdf;
  final VoidCallback? onShareTrendCsv;
  final String? chartExportMessage;
  final String? chartExportError;
  final ChartDefinition distributionDefinition;
  final ChartController distributionChartController;
  final bool showDistributionDataTable;
  final VoidCallback onToggleDistributionDataTable;

  @override
  Widget build(BuildContext context) {
    if (overview == null) {
      return const ForuiAlert(
        title: Text('لا توجد بيانات متاحة'),
        subtitle: Text('لا تتوفر مؤشرات ضمن الصلاحيات الحالية لهذا الحساب.'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            if (canReviewNetworks)
              ForuiButton(
                variant: ForuiButtonVariant.primary,
                onPress: onOpenNetworkReview,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('مراجعة طلبات الشبكات'),
                    if (pendingNetworkCount > 0) ...[
                      const SizedBox(width: 8),
                      ForuiBadge(
                        variant: ForuiBadgeVariant.secondary,
                        child: Text(pendingNetworkCount.toString()),
                      ),
                    ],
                  ],
                ),
              ),
            ...periodOptions.map(
              (option) => ForuiButton(
                variant: selectedPeriod == option.period
                    ? ForuiButtonVariant.primary
                    : ForuiButtonVariant.outline,
                onPress: () => onPeriodChanged(option.period),
                child: Text(option.label),
              ),
            ),
          ],
        ),
        if (errorMessage != null) ...[
          const SizedBox(height: 14),
          ForuiAlert(
            variant: ForuiAlertVariant.destructive,
            title: const Text('تعذر تحديث البيانات'),
            subtitle: Text(errorMessage!),
          ),
        ],
        if (isRefreshing) ...[
          const SizedBox(height: 12),
          const ForuiProgress(),
        ],
        if (entityMetrics.isNotEmpty) ...[
          const SizedBox(height: 22),
          PlatformDashboardMetricGroup(
            title: 'المؤشرات التشغيلية',
            metrics: entityMetrics,
          ),
        ],
        if (financialMetrics.isNotEmpty) ...[
          const SizedBox(height: 22),
          PlatformDashboardMetricGroup(
            title: 'المؤشرات المالية',
            metrics: financialMetrics,
          ),
        ],
        if (entityMetrics.isEmpty && financialMetrics.isEmpty) ...[
          const SizedBox(height: 22),
          const ForuiAlert(
            title: Text('لا توجد مؤشرات متاحة'),
            subtitle: Text('لم يُرجع الخادم مؤشرات ضمن صلاحيات حسابك.'),
          ),
        ],
        const SizedBox(height: 22),
        PlatformDashboardTrendChart(
          definition: trendChartDefinition,
          chartController: trendChartController,
          showDataTable: showTrendDataTable,
          onToggleDataTable: onToggleTrendDataTable,
          chartBoundaryKey: trendChartBoundaryKey,
          onExportPng: onExportTrendPng,
          onExportPdf: onExportTrendPdf,
          onExportCsv: onExportTrendCsv,
          onSharePng: onShareTrendPng,
          onSharePdf: onShareTrendPdf,
          onShareCsv: onShareTrendCsv,
          exportMessage: chartExportMessage,
          exportError: chartExportError,
        ),
        if (distributionDefinition.hasData || attention.isNotEmpty) ...[
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              if (!distributionDefinition.hasData) {
                return PlatformDashboardAttentionSection(groups: attention);
              }
              if (attention.isEmpty) {
                return PlatformDashboardDistributionSection(
                  definition: distributionDefinition,
                  chartController: distributionChartController,
                  showDataTable: showDistributionDataTable,
                  onToggleDataTable: onToggleDistributionDataTable,
                );
              }
              if (constraints.maxWidth < 960) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PlatformDashboardAttentionSection(groups: attention),
                    const SizedBox(height: 16),
                    PlatformDashboardDistributionSection(
                      definition: distributionDefinition,
                      chartController: distributionChartController,
                      showDataTable: showDistributionDataTable,
                      onToggleDataTable: onToggleDistributionDataTable,
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 6,
                    child: PlatformDashboardAttentionSection(groups: attention),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 5,
                    child: PlatformDashboardDistributionSection(
                      definition: distributionDefinition,
                      chartController: distributionChartController,
                      showDataTable: showDistributionDataTable,
                      onToggleDataTable: onToggleDistributionDataTable,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
        const SizedBox(height: 22),
        PlatformDashboardActivitySection(
          source: activitySource,
          isEmpty: overview!.recentActivity.isEmpty,
        ),
      ],
    );
  }
}
