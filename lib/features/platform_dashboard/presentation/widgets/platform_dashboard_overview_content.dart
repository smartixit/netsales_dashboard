import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_attention_view_data.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_period_option.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_activity_section.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_attention_section.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_trend_chart.dart';
import 'package:netsales_dashboard/widgets/dashboard_metrics/dashboard_metrics.dart';
import 'package:netsales_dashboard/widgets/data_grid/adapters/net_sales_data_grid_source.dart';
import 'package:netsales_dashboard/widgets/feedback/custom_state_view.dart';

class PlatformDashboardOverviewContent extends StatelessWidget {
  const PlatformDashboardOverviewContent({
    super.key,
    required this.overview,
    required this.metrics,
    required this.attention,
    required this.periodOptions,
    required this.selectedPeriod,
    required this.isRefreshing,
    required this.errorMessage,
    required this.onPeriodChanged,
    required this.onRefresh,
    required this.activitySource,
  });

  final PlatformDashboardOverviewEntity? overview;
  final List<DashboardMetricData> metrics;
  final List<PlatformDashboardAttentionViewData> attention;
  final List<PlatformDashboardPeriodOption> periodOptions;
  final PlatformDashboardPeriod selectedPeriod;
  final bool isRefreshing;
  final String? errorMessage;
  final ValueChanged<PlatformDashboardPeriod> onPeriodChanged;
  final VoidCallback onRefresh;
  final NetSalesDataGridSource<PlatformRecentActivityEntity> activitySource;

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
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: periodOptions
                .map(
                  (option) => FButton(
                    variant: selectedPeriod == option.period
                        ? FButtonVariant.primary
                        : FButtonVariant.outline,
                    onPress: () => onPeriodChanged(option.period),
                    child: Text(option.label),
                  ),
                )
                .toList(growable: false),
          ),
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
        const SizedBox(height: 22),
        PlatformDashboardTrendChart(overview: data),
        const SizedBox(height: 22),
        if (metrics.isEmpty)
          const CustomStateView.empty(
            title: 'لا توجد مؤشرات متاحة',
            subtitle: 'لم يُرجع الخادم مؤشرات ضمن صلاحيات حسابك.',
          )
        else
          DashboardMetricGrid(
            metrics: metrics,
            maximumColumns: 4,
            minimumCardWidth: 220,
            spacing: 16,
            runSpacing: 16,
          ),
        const SizedBox(height: 22),
        PlatformDashboardAttentionSection(groups: attention),
        const SizedBox(height: 22),
        PlatformDashboardActivitySection(
          source: activitySource,
          isEmpty: data.recentActivity.isEmpty,
        ),
      ],
    );
  }
}
