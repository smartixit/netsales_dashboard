import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_dashboard/data/datasources/platform_dashboard_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_dashboard/data/datasources/platform_dashboard_remote_data_source_impl.dart';
import 'package:netsales_dashboard/features/platform_dashboard/data/repositories/platform_dashboard_repository_impl.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/repositories/platform_dashboard_repository.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/usecases/get_platform_dashboard_overview_use_case.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/controllers/platform_dashboard_controller.dart';

class PlatformDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlatformDashboardRemoteDataSource>(
      () => const PlatformDashboardRemoteDataSourceImpl(),
    );
    Get.lazyPut<PlatformDashboardRepository>(
      () => PlatformDashboardRepositoryImpl(Get.find()),
    );
    Get.lazyPut(() => GetPlatformDashboardOverviewUseCase(Get.find()));
    Get.lazyPut(() => PlatformDashboardController(Get.find()));
  }
}
