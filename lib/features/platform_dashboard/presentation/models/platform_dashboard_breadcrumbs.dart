import 'package:netsales_dashboard/widgets/dashboard_layout/dashboard_layout.dart';

List<DashboardBreadcrumb> buildPlatformDashboardBreadcrumbs({
  required String selectedNavigationId,
  required bool isNetworkDetails,
  bool isTrashView = false,
  String? networkName,
}) {
  if (selectedNavigationId == 'network-review') {
    return const [
      DashboardBreadcrumb(label: 'إدارة الكيانات'),
      DashboardBreadcrumb(label: 'مراجعة الشبكات'),
    ];
  }

  if (selectedNavigationId == 'networks-directory') {
    if (isTrashView && !isNetworkDetails) {
      return const [
        DashboardBreadcrumb(label: 'إدارة الكيانات'),
        DashboardBreadcrumb(
          label: 'دليل الشبكات',
          id: 'networks-directory',
        ),
        DashboardBreadcrumb(label: 'سلة المحذوفات'),
      ];
    }

    if (isNetworkDetails) {
      final title = networkName?.trim();
      return [
        const DashboardBreadcrumb(label: 'إدارة الكيانات'),
        const DashboardBreadcrumb(
          label: 'دليل الشبكات',
          id: 'networks-directory',
        ),
        DashboardBreadcrumb(
          label: title == null || title.isEmpty ? 'ملف الشبكة' : title,
        ),
      ];
    }

    return const [
      DashboardBreadcrumb(label: 'إدارة الكيانات'),
      DashboardBreadcrumb(label: 'دليل الشبكات'),
    ];
  }

  return const [];
}
