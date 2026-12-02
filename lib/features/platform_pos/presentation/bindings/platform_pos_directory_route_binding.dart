import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/bindings/platform_dashboard_binding.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/controllers/platform_dashboard_controller.dart';

/// Reuses the platform shell's existing dependency graph without registering it
/// twice when the directory is opened from the dashboard.
class PlatformPosDirectoryRouteBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<PlatformDashboardController>() &&
        !Get.isPrepared<PlatformDashboardController>()) {
      PlatformDashboardBinding().dependencies();
    }
  }
}
