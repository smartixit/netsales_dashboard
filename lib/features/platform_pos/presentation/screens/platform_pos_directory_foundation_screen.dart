import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/controllers/platform_dashboard_controller.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_shell.dart';

/// Route foundation for the POS directory. The directory content is introduced
/// in the next implementation phase; this screen keeps the route and shell
/// integration testable without pretending that the directory is complete.
class PlatformPosDirectoryFoundationScreen extends GetView<PlatformDashboardController> {
  const PlatformPosDirectoryFoundationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlatformDashboardShell(
      selectedNavigationId: 'pos-directory',
      pageTitle: 'نقاط البيع',
      pageDescription: 'دليل نقاط البيع على مستوى المنصة',
      showNetworkManagement: controller.canViewNetworkManagement,
      showPosManagement: controller.canViewPosManagement,
      onOverviewSelected: controller.navigateToOverview,
      onNetworkDirectorySelected: controller.navigateToNetworkDirectory,
      onNetworkReviewSelected: controller.navigateToNetworkReview,
      onPosDirectorySelected: controller.navigateToPosDirectory,
      onLogout: controller.logout,
      isLoggingOut: controller.isLoggingOut.value,
      child: const Center(
        child: Text('سيتم استكمال محتوى دليل نقاط البيع في المرحلة التالية.'),
      ),
    );
  }
}
