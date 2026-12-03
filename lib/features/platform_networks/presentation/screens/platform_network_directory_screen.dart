import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_directory_controller.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_member_security_controller.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_view_data.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_directory_content.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/controllers/platform_dashboard_controller.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_breadcrumbs.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_shell.dart';

class PlatformNetworkDirectoryScreen extends GetView<PlatformNetworkDirectoryController> {
  const PlatformNetworkDirectoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dashboard = Get.find<PlatformDashboardController>();
    final memberSecurityController =
        Get.find<PlatformNetworkMemberSecurityController>();

    return Obx(() {
      final viewData = controller.viewData;
      final isNetworkDetails =
          viewData.section == PlatformNetworkDirectorySection.details;
      final breadcrumbs = buildPlatformDashboardBreadcrumbs(
        selectedNavigationId: 'networks-directory',
        isNetworkDetails: isNetworkDetails,
        isTrashView: viewData.isTrashView,
        networkName: viewData.selectedNetwork?.name,
      );

      return PlatformDashboardShell(
        sidebarCollapsed: dashboard.sidebarCollapsed.value,
        onSidebarCollapsedChanged: dashboard.setSidebarCollapsed,
        selectedNavigationId: 'networks-directory',
        pageTitle: isNetworkDetails
            ? viewData.selectedNetwork?.name ?? 'تفاصيل الشبكة'
            : viewData.isTrashView
                ? 'سلة الشبكات المحذوفة'
                : 'دليل الشبكات',
        pageDescription: isNetworkDetails
            ? 'ملف الشبكة وإدارتها وعلاقاتها التشغيلية وسجل قراراتها'
            : viewData.isTrashView
                ? 'إدارة الشبكات المحذوفة مؤقتاً واستعادتها دون تغيير حالتها التشغيلية'
                : 'سجل الكيانات وروابطها التشغيلية وقراراتها المسجلة',
        showPageHeader: !isNetworkDetails,
        pageHeaderEyebrow: isNetworkDetails
            ? 'PLATFORM NETWORK DOSSIER'
            : viewData.isTrashView
                ? 'PLATFORM NETWORK ARCHIVE'
                : 'PLATFORM ENTITY REGISTRY',
        showNetworkManagement: dashboard.canViewNetworkManagement,
        onOverviewSelected: dashboard.navigateToOverview,
        onNetworkDirectorySelected: controller.backToDirectory,
        onNetworkReviewSelected: dashboard.navigateToNetworkReview,
        onLogout: dashboard.logout,
        isLoggingOut: dashboard.isLoggingOut.value,
        breadcrumbs: breadcrumbs,
        onBreadcrumbTap: (id) {
          if (id == 'networks-directory') controller.backToDirectory();
        },
        child: PlatformNetworkDirectoryContent(
          data: viewData,
          callbacks: controller.viewCallbacks,
          memberSecurityController: memberSecurityController,
        ),
      );
    });
  }
}
