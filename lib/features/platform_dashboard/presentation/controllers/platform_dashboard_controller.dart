import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/widgets/charts/charting.dart';
import 'package:netsales_dashboard/core/routing/app_routes.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_review_controller.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_directory_controller.dart';
import 'package:netsales_dashboard/features/auth/domain/usecases/logout_use_case.dart';
import 'package:netsales_dashboard/widgets/dialogs/custom_animation_overlay.dart';
import 'package:netsales_dashboard/widgets/toasts/custom_snackbar.dart';
import 'package:netsales_dashboard/core/exceptions/app_exception.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/usecases/get_platform_dashboard_overview_use_case.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_attention_view_data.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_period_option.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/formatters/platform_dashboard_date_formatter.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/formatters/platform_dashboard_activity_formatter.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_activity_cell.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_trend_metric.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_metric_view_data.dart';
import 'package:netsales_dashboard/widgets/data_grid/adapters/net_sales_data_grid_source.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_column.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

/// Coordinates the platform overview and rejects stale responses when the
/// selected reporting period changes before an earlier request completes.
class PlatformDashboardController extends GetxController {
  PlatformDashboardController(
    this._getOverview,
    this._logoutUseCase,
    this.networkReviewController,
    this.networkDirectoryController,
  );

  final GetPlatformDashboardOverviewUseCase _getOverview;
  final LogoutUseCase _logoutUseCase;
  final PlatformNetworkReviewController networkReviewController;
  final PlatformNetworkDirectoryController networkDirectoryController;
  final PermissionService _permissions = PermissionService.to;

  final Rxn<PlatformDashboardOverviewEntity> overview = Rxn();
  final Rx<PlatformDashboardPeriod> selectedPeriod =
      PlatformDashboardPeriod.days30.obs;
  final RxnBool sidebarCollapsed = RxnBool();
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool isLoggingOut = false.obs;
  final RxBool isNetworkReviewOpen = false.obs;
  final RxBool isNetworkDirectoryOpen = false.obs;
  final RxBool showTrendDataTable = false.obs;
  final ChartController trendChartController = ChartController();
  final ChartController distributionChartController = ChartController();
  final RxBool showDistributionDataTable = false.obs;
  final GlobalKey trendChartBoundaryKey = GlobalKey();
  final RxnString chartExportMessage = RxnString();
  final RxnString chartExportError = RxnString();
  final RxnString errorMessage = RxnString();

  int _requestGeneration = 0;

  final TextEditingController activitySearchController =
      TextEditingController();
  final RxString activitySearchQuery = ''.obs;
  final Rxn<PlatformRecentActivityEntity> selectedActivity = Rxn();
  final Rx<PlatformDashboardTrendMetric> selectedTrendMetric =
      PlatformDashboardTrendMetric.subscriptions.obs;
  final Rxn<ChartPointInteraction> selectedTrendPoint = Rxn();
  final Rxn<ChartPointInteraction> selectedDistributionPoint = Rxn();

  List<PlatformRecentActivityEntity> _allRecentActivity = const [];

  late final NetSalesDataGridSource<PlatformRecentActivityEntity>
  activitySource = NetSalesDataGridSource<PlatformRecentActivityEntity>(
    items: const [],
    columns: [
      AppDataGridColumn(
        name: 'activity',
        label: 'العملية / الكيان',
        valueGetter: PlatformDashboardActivityFormatter.activityDisplayValue,
        cellBuilder: (_, row, _) => PlatformDashboardActivityCell(
          activity: row,
          kind: PlatformDashboardActivityCellKind.activity,
        ),
        minimumWidth: 300,
        columnWidthMode: ColumnWidthMode.lastColumnFill,
      ),
      AppDataGridColumn(
        name: 'module',
        label: 'الوحدة',
        valueGetter: (row) =>
            PlatformDashboardActivityFormatter.moduleLabel(row.module),
        cellBuilder: (_, row, _) => PlatformDashboardActivityCell(
          activity: row,
          kind: PlatformDashboardActivityCellKind.module,
        ),
        width: 160,
      ),
      AppDataGridColumn(
        name: 'actor',
        label: 'المنفّذ',
        valueGetter: (row) =>
            PlatformDashboardActivityFormatter.actorLabel(row.actorName),
        cellBuilder: (_, row, _) => PlatformDashboardActivityCell(
          activity: row,
          kind: PlatformDashboardActivityCellKind.actor,
        ),
        width: 165,
      ),
      AppDataGridColumn(
        name: 'source',
        label: 'المصدر',
        valueGetter: (row) =>
            PlatformDashboardActivityFormatter.sourceLabel(row.source),
        cellBuilder: (_, row, _) => PlatformDashboardActivityCell(
          activity: row,
          kind: PlatformDashboardActivityCellKind.source,
        ),
        width: 150,
      ),
      AppDataGridColumn(
        name: 'occurred_at',
        label: 'وقت التنفيذ',
        valueGetter: (row) => PlatformDashboardDateFormatter.format(
          row.occurredAt,
          fallback: 'غير مسجل',
        ),
        cellBuilder: (_, row, _) => PlatformDashboardActivityCell(
          activity: row,
          kind: PlatformDashboardActivityCellKind.timestamp,
        ),
        width: 180,
      ),
    ],
  );

  List<PlatformDashboardPeriodOption> get periodOptions => const [
    PlatformDashboardPeriodOption(
      period: PlatformDashboardPeriod.days7,
      label: 'آخر 7 أيام',
    ),
    PlatformDashboardPeriodOption(
      period: PlatformDashboardPeriod.days30,
      label: 'آخر 30 يوماً',
    ),
    PlatformDashboardPeriodOption(
      period: PlatformDashboardPeriod.days90,
      label: 'آخر 90 يوماً',
    ),
    PlatformDashboardPeriodOption(
      period: PlatformDashboardPeriod.months12,
      label: 'آخر 12 شهراً',
    ),
  ];

  List<PlatformDashboardMetricViewData> get entityMetricCards {
    final metrics = overview.value?.metrics;
    if (metrics == null) return const [];

    final result = <PlatformDashboardMetricViewData>[];
    if (metrics.networks != null) {
      result.add(
        PlatformDashboardMetricViewData(
          title: 'الشبكات',
          value: metrics.networks!.total.toString(),
          description:
              'النشطة: ${metrics.networks!.active} • قيد المراجعة: ${metrics.networks!.pending}',
        ),
      );
    }
    if (metrics.pos != null) {
      result.add(
        PlatformDashboardMetricViewData(
          title: 'نقاط البيع',
          value: metrics.pos!.total.toString(),
          description:
              'النشطة: ${metrics.pos!.active} • قيد المراجعة: ${metrics.pos!.pending}',
        ),
      );
    }
    if (metrics.subscriptions != null) {
      result.add(
        PlatformDashboardMetricViewData(
          title: 'الاشتراكات',
          value: metrics.subscriptions!.total.toString(),
          description:
              'النشطة: ${metrics.subscriptions!.active} • تنتهي خلال 7 أيام: ${metrics.subscriptions!.expiringWithin7Days}',
        ),
      );
    }
    if (metrics.support != null) {
      result.add(
        PlatformDashboardMetricViewData(
          title: 'تذاكر الدعم',
          value: metrics.support!.totalTickets.toString(),
          description: 'رسائل غير مقروءة: ${metrics.support!.unreadMessages}',
        ),
      );
    }
    return result;
  }

  List<PlatformDashboardMetricViewData> get financialMetricCards {
    final metrics = overview.value?.metrics;
    if (metrics == null) return const [];

    final result = <PlatformDashboardMetricViewData>[];
    if (metrics.sales != null) {
      result.add(
        PlatformDashboardMetricViewData(
          title: 'قيمة المبيعات',
          value: metrics.sales!.totalAmount,
          unit: 'ر.ي',
          description:
              'الفواتير: ${metrics.sales!.invoiceCount} • المحصل: ${metrics.sales!.paidAmount} ر.ي • المتبقي: ${metrics.sales!.outstandingAmount} ر.ي',
        ),
      );
    }
    if (metrics.expenses != null) {
      result.add(
        PlatformDashboardMetricViewData(
          title: 'إجمالي المصروفات',
          value: metrics.expenses!.totalAmount,
          unit: 'ر.ي',
          description: 'عدد المصروفات: ${metrics.expenses!.count}',
        ),
      );
    }
    return result;
  }

  List<PlatformDashboardAttentionViewData> get attentionCards {
    final attention = overview.value?.attention;
    if (attention == null) return const [];

    return attention.entries
        .map((entry) {
          return PlatformDashboardAttentionViewData(
            key: entry.key,
            label: _attentionLabel(entry.key),
            count: entry.value.count,
            items: entry.value.items,
          );
        })
        .toList(growable: false);
  }

  String _attentionLabel(String key) => switch (key) {
    'pending_networks' => 'طلبات اعتماد الشبكات',
    'pending_pos' => 'طلبات اعتماد نقاط البيع',
    'expiring_subscriptions' => 'اشتراكات قاربت على الانتهاء',
    'pending_trial_redemptions' => 'طلبات تفعيل التجربة',
    _ => key,
  };



  List<PlatformDashboardTrendMetric> get availableTrendMetrics {
    final charts = overview.value?.charts;
    if (charts == null) return const [];

    return [
      if (charts.subscriptionTrend.isNotEmpty)
        PlatformDashboardTrendMetric.subscriptions,
      if (charts.operationalActivity.isNotEmpty)
        PlatformDashboardTrendMetric.operationalActivity,
    ];
  }

  PlatformDashboardTrendMetric get effectiveTrendMetric {
    final available = availableTrendMetrics;
    if (available.contains(selectedTrendMetric.value)) {
      return selectedTrendMetric.value;
    }
    return available.isEmpty ? selectedTrendMetric.value : available.first;
  }

  List<PlatformTrendPointEntity> get selectedTrendPoints {
    final charts = overview.value?.charts;
    if (charts == null) return const [];

    return switch (effectiveTrendMetric) {
      PlatformDashboardTrendMetric.subscriptions => charts.subscriptionTrend,
      PlatformDashboardTrendMetric.operationalActivity =>
        charts.operationalActivity,
    };
  }

  PlatformTrendPointEntity? get latestTrendPoint {
    final points = selectedTrendPoints;
    return points.isEmpty ? null : points.last;
  }

  PlatformTrendPointEntity? get peakTrendPoint {
    final points = selectedTrendPoints;
    if (points.isEmpty) return null;

    var peak = points.first;
    for (final point in points.skip(1)) {
      if (point.value > peak.value) peak = point;
    }
    return peak;
  }

  String get operationalTrendLabel =>
      _permissions.canPlatform(AppPermissions.systemLogsView)
      ? 'نشاط سجلات النظام'
      : 'نشاط الدعم';

  void selectTrendMetric(PlatformDashboardTrendMetric metric) {
    if (!availableTrendMetrics.contains(metric)) return;
    selectedTrendMetric.value = metric;
    selectedTrendPoint.value = null;
  }

  void selectTrendPoint(ChartPointInteraction interaction) {
    selectedTrendPoint.value = interaction;
  }

  void clearSelectedTrendPoint() => selectedTrendPoint.value = null;

  void selectDistributionPoint(ChartPointInteraction interaction) {
    selectedDistributionPoint.value = interaction;
  }

  void clearSelectedDistributionPoint() =>
      selectedDistributionPoint.value = null;

  ChartDefinition get trendChartDefinition {
    final points = selectedTrendPoints;
    final metric = effectiveTrendMetric;
    if (points.isEmpty) {
      return ChartDefinition(
        family: ChartFamily.cartesian,
        type: ChartType.spline,
        series: const [],
        state: ChartState.empty,
        stateMessage: metric == PlatformDashboardTrendMetric.subscriptions
            ? 'لا توجد بيانات اشتراكات جديدة ضمن الفترة المحددة.'
            : 'لا توجد بيانات للنشاط التشغيلي ضمن الفترة المحددة.',
      );
    }

    final seriesName = metric == PlatformDashboardTrendMetric.subscriptions
        ? 'اشتراكات جديدة'
        : operationalTrendLabel;

    final series = ChartSeries(
      id: metric == PlatformDashboardTrendMetric.subscriptions
          ? 'subscription-trend'
          : 'platform-activity',
      name: seriesName,
      opacity: 1,
      strokeWidth: 3.2,
      data: points
          .map(
            (point) => ChartDataPoint(
              x: PlatformDashboardDateFormatter.format(point.label),
              label: PlatformDashboardDateFormatter.format(point.label),
              y: point.value,
            ),
          )
          .toList(growable: false),
    );

    return ChartDefinition(
      family: ChartFamily.cartesian,
      type: ChartType.spline,
      series: [series],
      options: ChartOptions(
        xAxis: ChartAxisConfig(
          kind: ChartAxisKind.category,
          labelRotation: points.length > 10 ? -30 : 0,
        ),
        yAxis: const ChartAxisConfig(
          kind: ChartAxisKind.numeric,
          minimum: 0,
        ),
        showLegend: false,
        showTooltip: true,
        showMarkers: true,
        enableTrackball: true,
        enableCrosshair: true,
        enableZoom: true,
        enablePinching: true,
        enablePanning: true,
        enableSelectionZooming: true,
        zoomMode: ChartZoomMode.horizontal,
        animationDuration: 620,
      ),
      state: ChartState.data,
      stateMessage: 'لا توجد بيانات للفترة المحددة.',
    );
  }

  ChartDefinition get providerDistributionDefinition {
    final distribution =
        overview.value?.charts.providerDistribution ?? const [];
    if (distribution.isEmpty) {
      return const ChartDefinition(
        family: ChartFamily.comparison,
        type: ChartType.stackedColumn,
        series: [],
        state: ChartState.empty,
        stateMessage: 'لا توجد بيانات لتوزيع الحالات.',
      );
    }

    final entityKeys = distribution.map((item) => item.entity).toSet();
    final statuses = distribution.map((item) => item.status).toSet();

    return ChartDefinition(
      family: ChartFamily.comparison,
      type: ChartType.stackedColumn,
      series: statuses.map((status) {
        final statusRows = distribution
            .where((item) => item.status == status)
            .toList(growable: false);
        return ChartSeries(
          id: status,
          name: statusRows.first.statusLabel,
          seriesWidth: 0.62,
          data: entityKeys.map((entity) {
            final value = statusRows
                .where((item) => item.entity == entity)
                .fold<int>(0, (total, item) => total + item.value);
            return ChartDataPoint(
              x: switch (entity.toLowerCase()) {
                'network' || 'networks' => 'الشبكات',
                'pos' || 'point_of_sale' || 'points_of_sale' => 'نقاط البيع',
                _ => entity.replaceAll('_', ' '),
              },
              y: value,
            );
          }).toList(growable: false),
        );
      }).toList(growable: false),
      options: ChartOptions(
        xAxis: const ChartAxisConfig(kind: ChartAxisKind.category),
        yAxis: const ChartAxisConfig(
          kind: ChartAxisKind.numeric,
          minimum: 0,
        ),
        showLegend: statuses.length > 1,
        showTooltip: true,
        showDataLabels: true,
        toggleSeriesVisibility: true,
        legendAtBottom: true,
        enableZoom: false,
        animationDuration: 560,
      ),
      state: ChartState.data,
    );
  }

  int get activityModuleCount => _allRecentActivity
      .map(
        (activity) => PlatformDashboardActivityFormatter.moduleLabel(
          activity.module,
        ),
      )
      .toSet()
      .length;

  void searchActivities(String query) {
    activitySearchQuery.value = query;
    _applyActivitySearch();
  }

  void clearActivitySearch() {
    activitySearchController.clear();
    activitySearchQuery.value = '';
    _applyActivitySearch();
  }

  void _applyActivitySearch() {
    final query = activitySearchQuery.value.trim().toLowerCase();
    if (query.isEmpty) {
      activitySource.replaceRows(_allRecentActivity);
      return;
    }

    final terms = query.split(RegExp(r'\s+'));
    final filtered = _allRecentActivity.where((activity) {
      final searchableFields = <String>[
        activity.id.toString(),
        activity.title,
        activity.module,
        PlatformDashboardActivityFormatter.moduleLabel(activity.module),
        activity.entityType,
        PlatformDashboardActivityFormatter.entityLabel(activity.entityType),
        activity.entityId?.toString() ?? '',
        activity.actorName ?? '',
        activity.source,
        PlatformDashboardActivityFormatter.sourceLabel(activity.source),
        PlatformDashboardDateFormatter.format(activity.occurredAt),
      ];
      final haystack = searchableFields.join(' ').toLowerCase();
      return terms.every((term) => haystack.contains(term));
    }).toList(growable: false);

    activitySource.replaceRows(filtered);
    final selected = selectedActivity.value;
    if (selected != null &&
        !filtered.any((activity) => activity.id == selected.id)) {
      selectedActivity.value = null;
    }
  }

  void selectActivity(PlatformRecentActivityEntity activity) {
    selectedActivity.value = activity;
  }

  void clearSelectedActivity() => selectedActivity.value = null;

  void toggleDistributionDataTable() {
    showDistributionDataTable.toggle();
  }


  Future<void> exportTrendPng() async {
    final result = await NetSalesChartsExportAdapter.savePng(
      boundaryKey: trendChartBoundaryKey,
      title: 'platform-subscription-and-activity-trends',
    );
    chartExportError.value = result.isSuccess ? null : result.errorMessage;
    chartExportMessage.value = result.isSuccess
        ? 'تم حفظ المخطط بصيغة PNG.'
        : null;
  }

  Future<void> exportTrendPdf() async {
    final result = await NetSalesChartsExportAdapter.savePdf(
      boundaryKey: trendChartBoundaryKey,
      title: 'platform-subscription-and-activity-trends',
    );
    chartExportError.value = result.isSuccess ? null : result.errorMessage;
    chartExportMessage.value = result.isSuccess
        ? 'تم حفظ المخطط بصيغة PDF.'
        : null;
  }

  Future<void> exportTrendCsv() async {
    final result = await NetSalesChartsExportAdapter.saveCsv(
      series: trendChartDefinition.series,
      title: 'platform-subscription-and-activity-trends',
    );
    chartExportError.value = result.isSuccess ? null : result.errorMessage;
    chartExportMessage.value = result.isSuccess
        ? 'تم تصدير بيانات المخطط بصيغة CSV.'
        : null;
  }

  Future<void> shareTrendPng() async {
    chartExportMessage.value = await NetSalesChartsExportAdapter.sharePng(
      boundaryKey: trendChartBoundaryKey,
      title: 'platform-subscription-and-activity-trends',
    )
        ? 'تمت مشاركة صورة المخطط.'
        : null;
    chartExportError.value = chartExportMessage.value == null
        ? 'تعذرت مشاركة صورة المخطط.'
        : null;
  }

  Future<void> shareTrendPdf() async {
    chartExportMessage.value = await NetSalesChartsExportAdapter.sharePdf(
      boundaryKey: trendChartBoundaryKey,
      title: 'platform-subscription-and-activity-trends',
    )
        ? 'تمت مشاركة ملف PDF.'
        : null;
    chartExportError.value = chartExportMessage.value == null
        ? 'تعذرت مشاركة ملف PDF.'
        : null;
  }

  Future<void> shareTrendCsv() async {
    chartExportMessage.value = await NetSalesChartsExportAdapter.shareCsv(
      series: trendChartDefinition.series,
      title: 'platform-subscription-and-activity-trends',
    )
        ? 'تمت مشاركة بيانات المخطط.'
        : null;
    chartExportError.value = chartExportMessage.value == null
        ? 'تعذرت مشاركة بيانات المخطط.'
        : null;
  }

  void toggleTrendDataTable() {
    showTrendDataTable.toggle();
  }

  bool get canViewNetworkManagement =>
      _permissions.canPlatform(AppPermissions.networksView);

  bool get canReviewNetworks => canViewNetworkManagement;

  int get pendingNetworkCount =>
      overview.value?.attention['pending_networks']?.count ?? 0;

  void openNetworkReview() {
    if (!canReviewNetworks) return;
    isNetworkDirectoryOpen.value = false;
    isNetworkReviewOpen.value = true;
    if (!networkReviewController.hasLoadedQueue.value) {
      networkReviewController.loadPendingNetworks();
    }
  }

  void closeNetworkReview() {
    isNetworkReviewOpen.value = false;
  }

  void _returnToPlatformDashboardRoute() {
    if (Get.currentRoute == AppRoutes.platformNetworks &&
        Get.previousRoute == AppRoutes.platformDashboard) {
      Get.back<void>();
      return;
    }

    if (Get.currentRoute != AppRoutes.platformDashboard) {
      Get.offNamed<void>(AppRoutes.platformDashboard);
    }
  }

  void navigateToOverview() {
    closeNetworkReview();
    isNetworkDirectoryOpen.value = false;
    _returnToPlatformDashboardRoute();
  }

  void navigateToNetworkDirectory() {
    if (!canViewNetworkManagement) return;
    closeNetworkReview();
    isNetworkDirectoryOpen.value = true;
  }

  void navigateToNetworkReview() {
    if (!canReviewNetworks) return;
    isNetworkDirectoryOpen.value = false;
    openNetworkReview();
    _returnToPlatformDashboardRoute();
  }

  void updateQueueSearch(String value) {
    networkReviewController.updateSearchQuery(value);
  }

  @override
  void onInit() {
    super.onInit();
    loadOverview();
  }

  void setSidebarCollapsed(bool collapsed) =>
      sidebarCollapsed.value = collapsed;

  Future<void> selectPeriod(PlatformDashboardPeriod period) async {
    if (selectedPeriod.value == period) return;
    selectedPeriod.value = period;
    await loadOverview();
  }

  Future<void> refreshOverview() => loadOverview();

  Future<void> logout() async {
    if (isLoggingOut.value || isClosed) return;

    try {
      isLoggingOut.value = true;
      await CustomAnimationOverlay.showLoading(
        message: 'جارٍ إنهاء جلسة المنصة...',
      );

      await _logoutUseCase.execute();

      if (isClosed) return;
      await CustomAnimationOverlay.showSuccess(
        message: 'تم تسجيل الخروج بنجاح.',
      );
      await Get.offAllNamed<void>(AppRoutes.login);
    } catch (error) {
      await CustomAnimationOverlay.hide();
      if (isClosed) return;
      CustomSnackbar.show(
        title: 'تعذر تسجيل الخروج',
        message: AppException.sanitizeMessage(
          error,
          fallback: 'تعذر إنهاء جلسة المنصة.',
        ),
        type: SnackType.error,
      );
    } finally {
      if (!isClosed) isLoggingOut.value = false;
      if (CustomAnimationOverlay.isShowing) {
        await CustomAnimationOverlay.hide();
      }
    }
  }

  Future<void> loadOverview() async {
    final generation = ++_requestGeneration;
    if (overview.value != null) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }
    errorMessage.value = null;

    try {
      final result = await _getOverview.execute(period: selectedPeriod.value);
      if (isClosed || generation != _requestGeneration) return;
      overview.value = result;
      selectedTrendPoint.value = null;
      selectedDistributionPoint.value = null;
      _allRecentActivity = result.recentActivity;
      selectedActivity.value = null;
      _applyActivitySearch();
    } catch (error) {
      if (isClosed || generation != _requestGeneration) return;
      errorMessage.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل بيانات لوحة المنصة.',
      );
    } finally {
      if (!isClosed && generation == _requestGeneration) {
        isLoading.value = false;
        isRefreshing.value = false;
      }
    }
  }

  @override
  void onClose() {
    _requestGeneration++;
    activitySearchController.dispose();
    activitySource.disposeColumnLayoutNotifier();
    super.onClose();
  }
}
