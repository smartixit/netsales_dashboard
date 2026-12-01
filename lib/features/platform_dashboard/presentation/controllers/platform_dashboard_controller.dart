import 'package:get/get.dart';
import 'package:netsales_dashboard/core/exceptions/app_exception.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/usecases/get_platform_dashboard_overview_use_case.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_column.dart';
import 'package:netsales_dashboard/widgets/data_grid/adapters/net_sales_data_grid_source.dart';
import 'package:netsales_dashboard/widgets/dashboard_metrics/dashboard_metrics.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_attention_view_data.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_period_option.dart';

class PlatformDashboardController extends GetxController {
  PlatformDashboardController(this._getOverview);
  final GetPlatformDashboardOverviewUseCase _getOverview;
  final Rxn<PlatformDashboardOverviewEntity> overview = Rxn();
  final Rx<PlatformDashboardPeriod> selectedPeriod =
      PlatformDashboardPeriod.days30.obs;
  final RxBool sidebarCollapsed = false.obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxnString errorMessage = RxnString();
  int _generation = 0;

  late final NetSalesDataGridSource<PlatformRecentActivityEntity>
  activitySource = NetSalesDataGridSource<PlatformRecentActivityEntity>(
    items: const [],
    columns: [
      AppDataGridColumn(
        name: 'activity',
        label: 'النشاط',
        valueGetter: (row) => row.title,
        width: 280,
        allowSorting: false,
        allowFiltering: false,
      ),
      AppDataGridColumn(
        name: 'module',
        label: 'الوحدة',
        valueGetter: (row) => row.module,
        width: 140,
        allowSorting: false,
        allowFiltering: false,
      ),
      AppDataGridColumn(
        name: 'actor',
        label: 'المنفذ',
        valueGetter: (row) => row.actorName ?? '—',
        width: 180,
        allowSorting: false,
        allowFiltering: false,
      ),
      AppDataGridColumn(
        name: 'occurred_at',
        label: 'التاريخ',
        valueGetter: (row) => row.occurredAt ?? '—',
        width: 190,
        allowSorting: false,
        allowFiltering: false,
      ),
    ],
  );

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

  @override
  Future<void> refresh() => loadOverview();

  Future<void> loadOverview() async {
    final generation = ++_generation;
    if (overview.value != null) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }
    errorMessage.value = null;
    try {
      final result = await _getOverview.execute(period: selectedPeriod.value);
      if (isClosed || generation != _generation) return;
      overview.value = result;
      activitySource.replaceRows(result.recentActivity);
    } catch (error) {
      if (isClosed || generation != _generation) return;
      errorMessage.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل بيانات لوحة المنصة.',
      );
    } finally {
      if (!isClosed && generation == _generation) {
        isLoading.value = false;
        isRefreshing.value = false;
      }
    }
  }

  @override
  void onClose() {
    _generation++;
    super.onClose();
  }
}
