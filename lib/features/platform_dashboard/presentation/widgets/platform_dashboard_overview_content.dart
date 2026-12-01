import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:forui_assets/forui_assets.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/core/services/theme_service.dart';
import 'package:netsales_dashboard/widgets/charts/src/enums/chart_state.dart';
import 'package:netsales_dashboard/widgets/charts/src/models/chart_series.dart' as dashboard_chart;
import 'package:netsales_dashboard/widgets/charts/src/models/chart_data_point.dart' as dashboard_chart;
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
    required this.selectedPeriod,
    required this.isRefreshing,
    required this.errorMessage,
    required this.onPeriodChanged,
    required this.onRefresh,
    required this.activitySource,
  });

  final PlatformDashboardOverviewEntity? overview;
  final PlatformDashboardPeriod selectedPeriod;
  final bool isRefreshing;
  final String? errorMessage;
  final ValueChanged<PlatformDashboardPeriod> onPeriodChanged;
  final VoidCallback onRefresh;
  final NetSalesDataGridSource<PlatformRecentActivityEntity> activitySource;

  @override
  Widget build(BuildContext context) {
    final data = overview;
    if (data == null) return const Center(child: CustomStateView.empty(
      title: 'لا توجد بيانات متاحة',
      subtitle: 'لا تتوفر مؤشرات ضمن الصلاحيات الحالية لهذا الحساب.',
    ));
    final theme = context.theme;
    final metrics = _metrics(data);
    return Column(children: [
      Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(28, 18, 28, 12),
        child: Row(children: [
          const Expanded(child: Text('NetSales  /  لوحة المنصة')),
          FButton.icon(
            variant: FButtonVariant.ghost,
            onPress: onRefresh,
            child: const Icon(FLucideIcons.refreshCw),
          ),
          const SizedBox(width: 8),
          FButton.icon(
            variant: FButtonVariant.ghost,
            onPress: () {},
            child: const Icon(FLucideIcons.bell),
          ),
        ]),
      ),
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(28, 24, 28, 30),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 14,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('لوحة تحكم المنصة', style: theme.typography.xl.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('ملخص الأداء والعمليات الفعلية في NetSales',
                  style: theme.typography.sm.copyWith(color: theme.colors.mutedForeground)),
              ]),
              Wrap(spacing: 7, children: PlatformDashboardPeriod.values.map((period) => FButton(
                variant: selectedPeriod == period ? FButtonVariant.primary : FButtonVariant.outline,
                onPress: () => onPeriodChanged(period),
                child: Text(period.label),
              )).toList(growable: false)),
            ],
          ),
          const SizedBox(height: 22),
          if (errorMessage != null) CustomStateView.error(
            title: 'تعذر تحديث البيانات',
            subtitle: errorMessage,
            presentation: CustomStatePresentation.banner,
            onAction: onRefresh,
          ),
          if (isRefreshing) const LinearProgressIndicator(),
          _buildTrendCards(data),
          const SizedBox(height: 22),
          if (metrics.isEmpty) const CustomStateView.empty(
            title: 'لا توجد مؤشرات متاحة',
            subtitle: 'لم يُرجع الخادم مؤشرات ضمن صلاحيات حسابك.',
          ) else DashboardMetricGrid(
            metrics: metrics, maximumColumns: 4, minimumCardWidth: 220,
            spacing: 16, runSpacing: 16,
          ),
          const SizedBox(height: 22),
          _buildAttention(data),
          const SizedBox(height: 22),
          _buildActivity(data),
          const SizedBox(height: 14),
          _buildActivityTable(data),
        ]),
      )),
    ]);
  }

  List<DashboardMetricData> _metrics(PlatformDashboardOverviewEntity data) {
    final result = <DashboardMetricData>[];
    final m = data.metrics;
    if (m.networks != null) result.add(DashboardMetricData(
      id: 'networks', title: 'إجمالي الشبكات', value: m.networks!.total.toString(),
      variant: DashboardMetricVariant.standard, tone: DashboardMetricTone.primary,
      description: 'النشطة: ${m.networks!.active} • قيد المراجعة: ${m.networks!.pending}',
    ));
    if (m.pos != null) result.add(DashboardMetricData(
      id: 'pos', title: 'إجمالي نقاط البيع', value: m.pos!.total.toString(),
      variant: DashboardMetricVariant.standard, tone: DashboardMetricTone.info,
      description: 'النشطة: ${m.pos!.active} • قيد المراجعة: ${m.pos!.pending}',
    ));
    if (m.subscriptions != null) result.add(DashboardMetricData(
      id: 'subscriptions', title: 'الاشتراكات', value: m.subscriptions!.total.toString(),
      variant: DashboardMetricVariant.standard, tone: DashboardMetricTone.success,
      description: 'النشطة: ${m.subscriptions!.active} • تنتهي خلال 7 أيام: ${m.subscriptions!.expiringWithin7Days}',
    ));
    if (m.support != null) result.add(DashboardMetricData(
      id: 'support', title: 'تذاكر الدعم', value: m.support!.totalTickets.toString(),
      variant: DashboardMetricVariant.standard, tone: DashboardMetricTone.warning,
      description: 'رسائل غير مقروءة: ${m.support!.unreadMessages}',
    ));
    if (m.sales != null) result.add(DashboardMetricData(
      id: 'sales', title: 'عدد فواتير البيع', value: m.sales!.invoiceCount.toString(),
      variant: DashboardMetricVariant.standard, tone: DashboardMetricTone.primary,
      description: 'الإجمالي: ${m.sales!.totalAmount} • المحصل: ${m.sales!.paidAmount}',
    ));
    if (m.expenses != null) result.add(DashboardMetricData(
      id: 'expenses', title: 'عدد المصروفات', value: m.expenses!.count.toString(),
      variant: DashboardMetricVariant.standard, tone: DashboardMetricTone.danger,
      description: 'الإجمالي: ${m.expenses!.totalAmount}',
    ));
    return result;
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
        data: subscriptions.map((point) => dashboard_chart.ChartDataPoint(
          x: point.label, y: point.value,
        )).toList(growable: false),
      ),
      dashboard_chart.ChartSeries(
        id: 'activity',
        name: 'النشاط التشغيلي',
        color: const Color(0xFF9CA3AF),
        data: activity.map((point) => dashboard_chart.ChartDataPoint(
          x: point.label, y: point.value,
        )).toList(growable: false),
      ),
    ];
    return ChartCard(
      title: 'نظرة عامة على النشاط',
      description: 'الاتجاهات الزمنية الفعلية التي أعادها الخادم للفترة المحددة',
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

  Widget _buildAttention(PlatformDashboardOverviewEntity data) {
    if (data.attention.isEmpty) return const SizedBox.shrink();
    return _section('يتطلب المتابعة', data.attention.entries.map((entry) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(children: [
        Expanded(child: Text(_attentionLabel(entry.key))),
        Text(entry.value.count.toString(), style: const TextStyle(fontWeight: FontWeight.w700)),
      ]),
    )).toList(growable: false));
  }

  String _attentionLabel(String key) => switch (key) {
    'pending_networks' => 'طلبات اعتماد الشبكات',
    'pending_pos' => 'طلبات اعتماد نقاط البيع',
    'expiring_subscriptions' => 'اشتراكات قاربت على الانتهاء',
    'pending_trial_redemptions' => 'طلبات تفعيل التجربة',
    _ => key,
  };

  Widget _buildActivity(PlatformDashboardOverviewEntity data) {
    if (data.recentActivity.isEmpty) return const SizedBox.shrink();
    return _section('آخر النشاطات', data.recentActivity.map((item) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 3),
          Text(item.actorName ?? item.module, style: const TextStyle(fontSize: 11)),
        ])),
        const SizedBox(width: 16),
        Text(item.occurredAt ?? '—', style: const TextStyle(fontSize: 11)),
      ]),
    )).toList(growable: false));
  }


  Widget _buildActivityTable(PlatformDashboardOverviewEntity data) {
    if (data.recentActivity.isEmpty) return const SizedBox.shrink();
    return _section('سجل النشاطات التفصيلي', [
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

  Widget _section(String title, List<Widget> children) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xFF353535)),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      ...children,
    ]),
  );
}