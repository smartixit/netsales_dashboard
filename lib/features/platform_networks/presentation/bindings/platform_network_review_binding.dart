import 'package:get/get.dart';
import 'package:netsales_dashboard/core/services/platform_capability_service.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';
import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_review_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_review_remote_data_source_impl.dart';
import 'package:netsales_dashboard/features/platform_networks/data/repositories/platform_network_review_repository_impl.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_review_repository.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/approve_platform_network_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_pending_networks_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_review_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/reject_platform_network_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_review_controller.dart';

class PlatformNetworkReviewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PlatformNetworkReviewRemoteDataSource>(
      () => const PlatformNetworkReviewRemoteDataSourceImpl(),
    );
    Get.lazyPut<PlatformNetworkReviewRepository>(
      () => PlatformNetworkReviewRepositoryImpl(Get.find()),
    );
    Get.lazyPut(() => GetPendingNetworksUseCase(Get.find()));
    Get.lazyPut(() => GetPlatformNetworkReviewUseCase(Get.find()));
    Get.lazyPut(() => ApprovePlatformNetworkUseCase(Get.find()));
    Get.lazyPut(() => RejectPlatformNetworkUseCase(Get.find()));
    Get.lazyPut(
      () => PlatformNetworkReviewController(
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        const PlatformCapabilityService(),
        Get.find<PlatformNetworkCommercialController>(),
      ),
    );
  }
}
