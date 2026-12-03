import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/bindings/platform_network_directory_binding.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/bindings/platform_dashboard_binding.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/controllers/platform_dashboard_controller.dart';

class PlatformNetworkDirectoryRouteBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<PlatformDashboardController>() &&
        !Get.isPrepared<PlatformDashboardController>()) {
      PlatformDashboardBinding().dependencies();
    }
    PlatformNetworkDirectoryBinding().dependencies();
    Get.find<PlatformDashboardController>().navigateToNetworkDirectory();
  }
}
