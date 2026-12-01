import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart' hide FLucideIcons;
import 'package:forui_lucide/forui_lucide.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_attention_view_data.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_period_option.dart';
import 'package:netsales_dashboard/widgets/charts/src/enums/chart_state.dart';
import 'package:netsales_dashboard/widgets/charts/src/models/chart_series.dart'
    as dashboard_chart;
import 'package:netsales_dashboard/widgets/charts/src/models/chart_data_point.dart'
    as dashboard_chart;
import 'package:netsales_dashboard/widgets/charts/src/widgets/chart_card.dart';
import 'package:netsales_dashboard/widgets/dashboard_metrics/dashboard_metrics.dart';
import 'package:netsales_dashboard/widgets/data_grid/app_data_grid.dart';
import 'package:netsales_dashboard/widgets/data_grid/adapters/net_sales_data_grid_source.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_features.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_state.dart';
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
        if (isRefreshing) ...[const SizedBox(height: 12), const FProgress()],
        const SizedBox(height: 22),
        _buildTrendCards(data),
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
        _buildAttention(context, attention),
        const SizedBox(height: 22),
        _buildActivityTable(context, data),
      ],
    );
  }

  Widget _buildTrendCards(PlatformDashboardOverviewEntity data) {
    final subscriptions = data.charts.subscriptionTrend;
    final activity = data.charts.operationalActivity;
    final hasData = subscriptions.isNotEmpty || activity.isNotEmpty;
    final chartSeries = <dashboard_chart.ChartSeries>[
      dashboard_chart.ChartSeries(
        id: 'subscriptions',
        name: 'الاشتراكات',
        color: const Color(0xFF3B82F6),
        data: subscriptions
            .map(
              (point) => dashboard_chart.ChartDataPoint(
                x: point.label,
                y: point.value,
              ),
            )
            .toList(growable: false),
      ),
      dashboard_chart.ChartSeries(
        id: 'activity',
        name: 'النشاط التشغيلي',
        color: const Color(0xFF9CA3AF),
        data: activity
            .map(
              (point) => dashboard_chart.ChartDataPoint(
                x: point.label,
                y: point.value,
              ),
            )
            .toList(growable: false),
      ),
    ];
    return ChartCard(
      title: 'نظرة عامة على النشاط',
      description:
          'الاتجاهات الزمنية الفعلية التي أعادها الخادم للفترة المحددة',
      height: 330,
      state: hasData ? ChartState.data : ChartState.empty,
      stateMessage: 'لا توجد بيانات للفترة المحددة',
      series: chartSeries,
      chart: SfCartesianChart(
        plotAreaBorderWidth: 0,
        legend: const Legend(isVisible: true, position: LegendPosition.bottom),
        tooltipBehavior: TooltipBehavior(enable: true),
        primaryXAxis: const CategoryAxis(
          majorGridLines: MajorGridLines(width: 0),
        ),
        primaryYAxis: const NumericAxis(
          minimum: 0,
          majorGridLines: MajorGridLines(width: .5),
        ),
        series: <CartesianSeries<PlatformTrendPointEntity, String>>[
          SplineAreaSeries<PlatformTrendPointEntity, String>(
            name: 'الاشتراكات',
            dataSource: subscriptions,
            xValueMapper: (point, _) => point.label,
            yValueMapper: (point, _) => point.value,
            borderColor: const Color(0xFF3B82F6),
            borderWidth: 2.4,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x553B82F6), Color(0x003B82F6)],
            ),
          ),
          SplineAreaSeries<PlatformTrendPointEntity, String>(
            name: 'النشاط التشغيلي',
            dataSource: activity,
            xValueMapper: (point, _) => point.label,
            yValueMapper: (point, _) => point.value,
            borderColor: const Color(0xFF9CA3AF),
            borderWidth: 2.2,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x559CA3AF), Color(0x009CA3AF)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttention(
    BuildContext context,
    List<PlatformDashboardAttentionViewData> attention,
  ) {
    if (attention.isEmpty) return const SizedBox.shrink();
    return _section(
      context,
      'يتطلب المتابعة',
      attention
          .map((group) {
            final items = group.items.take(3).toList(growable: false);
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(group.label)),
                      Text(
                        group.count.toString(),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  if (items.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    ...items.map(
                      (item) => Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: 12,
                          top: 5,
                        ),
                        child: Row(
                          children: [
                            const Icon(FLucideIcons.circleDot, size: 13),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    item.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            if (item.dueAt != null)
                              Text(
                                item.dueAt!,
                                style: const TextStyle(fontSize: 10),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          })
          .toList(growable: false),
    );
  }

  Widget _buildActivityTable(
    BuildContext context,
    PlatformDashboardOverviewEntity data,
  ) {
    if (data.recentActivity.isEmpty) return const SizedBox.shrink();
    return _section(context, 'آخر النشاطات', [
      SizedBox(
        height: 360,
        child: AppDataGrid<PlatformRecentActivityEntity>(
          source: activitySource,
          viewState: AppDataGridViewState.success,
          features: const AppDataGridFeatures(
            allowSorting: false,
            allowFiltering: false,
            allowSelection: false,
            allowColumnResizing: false,
            allowColumnDragging: false,
            rowHeight: 54,
            headerRowHeight: 48,
          ),
          emptyTitle: 'لا توجد نشاطات',
          emptyMessage: 'ستظهر أحدث نشاطات المنصة هنا.',
        ),
      ),
    ]);
  }

  Widget _section(BuildContext context, String title, List<Widget> children) {
    final theme = context.theme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colors.background,
        border: Border.all(color: theme.colors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}
