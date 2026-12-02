import 'package:get/get.dart';
import 'package:netsales_dashboard/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:netsales_dashboard/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:netsales_dashboard/features/auth/domain/repositories/auth_repository.dart';
import 'package:netsales_dashboard/features/auth/domain/usecases/logout_use_case.dart';
import 'package:netsales_dashboard/features/platform_dashboard/data/datasources/platform_dashboard_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_dashboard/data/datasources/platform_dashboard_remote_data_source_impl.dart';
import 'package:netsales_dashboard/features/platform_dashboard/data/repositories/platform_dashboard_repository_impl.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/repositories/platform_dashboard_repository.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/usecases/get_platform_dashboard_overview_use_case.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/controllers/platform_dashboard_controller.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/coordinators/platform_network_review_dialog_coordinator.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/bindings/platform_network_directory_binding.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/bindings/platform_network_review_binding.dart';
import 'package:netsales_dashboard/features/platform_notifications/presentation/bindings/platform_notification_binding.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/bindings/platform_billing_binding.dart';

class PlatformDashboardBinding extends Bindings {
  @override
  void dependencies() {
    PlatformBillingBinding().dependencies();
    PlatformNetworkReviewBinding().dependencies();
    PlatformNetworkDirectoryBinding().dependencies();
    PlatformNotificationBinding().dependencies();
    if (!Get.isRegistered<AuthRepository>()) {
      Get.lazyPut<AuthRepository>(
        () => AuthRepositoryImpl(Get.find<AuthRemoteDataSource>()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<LogoutUseCase>()) {
      Get.lazyPut<LogoutUseCase>(
        () => LogoutUseCase(Get.find<AuthRepository>()),
        fenix: true,
      );
    }

    Get.lazyPut<PlatformDashboardRemoteDataSource>(
      () => const PlatformDashboardRemoteDataSourceImpl(),
    );
    Get.lazyPut<PlatformDashboardRepository>(
      () => PlatformDashboardRepositoryImpl(Get.find()),
    );
    Get.lazyPut(() => GetPlatformDashboardOverviewUseCase(Get.find()));
    Get.lazyPut(
      () => PlatformDashboardController(
        Get.find<GetPlatformDashboardOverviewUseCase>(),
        Get.find<LogoutUseCase>(),
        Get.find(),
        Get.find(),
      ),
    );
    Get.lazyPut<PlatformNetworkReviewDialogCoordinator>(
      () => PlatformNetworkReviewDialogCoordinator(
        Get.find<PlatformDashboardController>(),
      ),
      fenix: true,
    );
  }
}
