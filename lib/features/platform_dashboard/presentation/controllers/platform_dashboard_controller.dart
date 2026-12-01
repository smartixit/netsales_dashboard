import 'package:get/get.dart';
import 'package:netsales_dashboard/core/exceptions/app_exception.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/usecases/get_platform_dashboard_overview_use_case.dart';

class PlatformDashboardController extends GetxController {
  PlatformDashboardController(this._getOverview);
  final GetPlatformDashboardOverviewUseCase _getOverview;
  final Rxn<PlatformDashboardOverviewEntity> overview = Rxn();
  final Rx<PlatformDashboardPeriod> selectedPeriod = PlatformDashboardPeriod.days30.obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxnString errorMessage = RxnString();
  int _generation = 0;

  @override
  void onInit() { super.onInit(); loadOverview(); }

  Future<void> selectPeriod(PlatformDashboardPeriod period) async {
    if (selectedPeriod.value == period) return;
    selectedPeriod.value = period;
    await loadOverview();
  }

  Future<void> refresh() => loadOverview(isRefresh: true);

  Future<void> loadOverview({bool isRefresh = false}) async {
    if (isLoading.value && !isRefresh) return;
    final generation = ++_generation;
    if (isRefresh && overview.value != null) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }
    errorMessage.value = null;
    try {
      final result = await _getOverview.execute(period: selectedPeriod.value);
      if (isClosed || generation != _generation) return;
      overview.value = result;
    } catch (error) {
      if (isClosed || generation != _generation) return;
      errorMessage.value = AppException.sanitizeMessage(
        error, fallback: 'تعذر تحميل بيانات لوحة المنصة.',
      );
    } finally {
      if (!isClosed && generation == _generation) {
        isLoading.value = false;
        isRefreshing.value = false;
      }
    }
  }

  @override
  void onClose() { _generation++; super.onClose(); }
}