import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_attention_view_data.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_period_option.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_activity_section.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_attention_section.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_distribution_section.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_metric_group.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_trend_chart.dart';
import 'package:netsales_dashboard/widgets/dashboard_metrics/dashboard_metrics.dart';
import 'package:netsales_dashboard/widgets/data_grid/adapters/net_sales_data_grid_source.dart';
import 'package:netsales_dashboard/widgets/feedback/custom_state_view.dart';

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
  });

  final PlatformDashboardOverviewEntity? overview;
  final List<DashboardMetricData> entityMetrics;
  final List<DashboardMetricData> financialMetrics;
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

  @override
  Widget build(BuildContext context) {
    final data = overview;
    if (data == null) {
      return const CustomStateView.empty(
        title: 'لا توجد بيانات متاحة',
        subtitle: 'لا تتوفر مؤشرات ضمن الصلاحيات الحالية لهذا الحساب.',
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
              FButton(
                variant: FButtonVariant.primary,
                onPress: onOpenNetworkReview,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('مراجعة طلبات الشبكات'),
                    if (pendingNetworkCount > 0) ...[
                      const SizedBox(width: 8),
                      FBadge(
                        variant: FBadgeVariant.secondary,
                        child: Text(pendingNetworkCount.toString()),
                      ),
                    ],
                  ],
                ),
              ),
            ...periodOptions.map(
              (option) => FButton(
                variant: selectedPeriod == option.period
                    ? FButtonVariant.primary
                    : FButtonVariant.outline,
                onPress: () => onPeriodChanged(option.period),
                child: Text(option.label),
              ),
            ),
          ],
        ),
        if (errorMessage != null) ...[
          const SizedBox(height: 14),
          CustomStateView.error(
            title: 'تعذر تحديث البيانات',
            subtitle: errorMessage,
            presentation: CustomStatePresentation.banner,
            onAction: onRefresh,
          ),
        ],
        if (isRefreshing) ...[
          const SizedBox(height: 12),
          const FProgress(),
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
          const CustomStateView.empty(
            title: 'لا توجد مؤشرات متاحة',
            subtitle: 'لم يُرجع الخادم مؤشرات ضمن صلاحيات حسابك.',
          ),
        ],
        const SizedBox(height: 22),
        PlatformDashboardTrendChart(overview: data),
        if (data.charts.providerDistribution.isNotEmpty || attention.isNotEmpty) ...[
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final distribution = PlatformDashboardDistributionSection(
                distribution: data.charts.providerDistribution,
              );
              final followUp = PlatformDashboardAttentionSection(
                groups: attention,
              );

              if (data.charts.providerDistribution.isEmpty) return followUp;
              if (attention.isEmpty) return distribution;
              if (constraints.maxWidth < 960) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    followUp,
                    const SizedBox(height: 16),
                    distribution,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: followUp),
                  const SizedBox(width: 16),
                  Expanded(flex: 5, child: distribution),
                ],
              );
            },
          ),
        ],
        const SizedBox(height: 22),
        PlatformDashboardActivitySection(
          source: activitySource,
          isEmpty: data.recentActivity.isEmpty,
        ),
      ],
    );
  }
}
