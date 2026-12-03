import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/widgets/charts/charting.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_attention_view_data.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_metric_view_data.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_period_option.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_trend_metric.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_activity_section.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_attention_section.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_control_bar.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_distribution_section.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_metric_group.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_trend_chart.dart';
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
    required this.activityTotalCount,
    required this.activityModuleCount,
    required this.activitySearchController,
    required this.activitySearchQuery,
    required this.onActivitySearchChanged,
    required this.onClearActivitySearch,
    required this.selectedActivity,
    required this.onActivitySelected,
    required this.onClearActivitySelection,
    required this.canReviewNetworks,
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
    required this.availableTrendMetrics,
    required this.selectedTrendMetric,
    required this.onTrendMetricChanged,
    required this.latestTrendPoint,
    required this.peakTrendPoint,
    required this.selectedTrendPoint,
    required this.onTrendPointTap,
    required this.onClearSelectedTrendPoint,
    required this.distributionDefinition,
    required this.distributionChartController,
    required this.showDistributionDataTable,
    required this.onToggleDistributionDataTable,
    required this.selectedDistributionPoint,
    required this.onDistributionPointTap,
    required this.onClearSelectedDistributionPoint,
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
  final int activityTotalCount;
  final int activityModuleCount;
  final TextEditingController activitySearchController;
  final String activitySearchQuery;
  final ValueChanged<String> onActivitySearchChanged;
  final VoidCallback onClearActivitySearch;
  final PlatformRecentActivityEntity? selectedActivity;
  final ValueChanged<PlatformRecentActivityEntity> onActivitySelected;
  final VoidCallback onClearActivitySelection;
  final bool canReviewNetworks;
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
  final List<PlatformDashboardTrendMetric> availableTrendMetrics;
  final PlatformDashboardTrendMetric selectedTrendMetric;
  final ValueChanged<PlatformDashboardTrendMetric> onTrendMetricChanged;
  final PlatformTrendPointEntity? latestTrendPoint;
  final PlatformTrendPointEntity? peakTrendPoint;
  final ChartPointInteraction? selectedTrendPoint;
  final ValueChanged<ChartPointInteraction> onTrendPointTap;
  final VoidCallback onClearSelectedTrendPoint;
  final ChartDefinition distributionDefinition;
  final ChartController distributionChartController;
  final bool showDistributionDataTable;
  final VoidCallback onToggleDistributionDataTable;
  final ChartPointInteraction? selectedDistributionPoint;
  final ValueChanged<ChartPointInteraction> onDistributionPointTap;
  final VoidCallback onClearSelectedDistributionPoint;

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
        PlatformDashboardControlBar(
          periodOptions: periodOptions,
          selectedPeriod: selectedPeriod,
          generatedAt: overview!.generatedAt,
          periodStart: overview!.period.from,
          periodEnd: overview!.period.to,
          isRefreshing: isRefreshing,
          onPeriodChanged: onPeriodChanged,
          onRefresh: onRefresh,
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
        const SizedBox(height: 18),
        PlatformDashboardAttentionSection(
          groups: attention,
          canReviewNetworks: canReviewNetworks,
          onOpenNetworkReview: onOpenNetworkReview,
        ),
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
        const SizedBox(height: 24),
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
          availableMetrics: availableTrendMetrics,
          selectedMetric: selectedTrendMetric,
          onMetricChanged: onTrendMetricChanged,
          latestPoint: latestTrendPoint,
          peakPoint: peakTrendPoint,
          selectedPoint: selectedTrendPoint,
          onPointTap: onTrendPointTap,
          onClearSelectedPoint: onClearSelectedTrendPoint,
        ),
        if (distributionDefinition.hasData) ...[
          const SizedBox(height: 24),
          PlatformDashboardDistributionSection(
            definition: distributionDefinition,
            chartController: distributionChartController,
            showDataTable: showDistributionDataTable,
            onToggleDataTable: onToggleDistributionDataTable,
            selectedPoint: selectedDistributionPoint,
            onPointTap: onDistributionPointTap,
            onClearSelectedPoint: onClearSelectedDistributionPoint,
          ),
        ],
        const SizedBox(height: 24),
        PlatformDashboardActivitySection(
          source: activitySource,
          isEmpty: overview!.recentActivity.isEmpty,
          totalCount: activityTotalCount,
          moduleCount: activityModuleCount,
          searchController: activitySearchController,
          searchQuery: activitySearchQuery,
          onSearchChanged: onActivitySearchChanged,
          onClearSearch: onClearActivitySearch,
          selectedActivity: selectedActivity,
          onActivitySelected: onActivitySelected,
          onClearSelection: onClearActivitySelection,
        ),
      ],
    );
  }
}
