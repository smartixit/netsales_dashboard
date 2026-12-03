import 'package:netsales_dashboard/widgets/dashboard_layout/dashboard_layout.dart';

List<DashboardBreadcrumb> buildPlatformDashboardBreadcrumbs({
  required String selectedNavigationId,
  required bool isNetworkDetails,
  bool isTrashView = false,
  String? networkName,
}) {
  const home = DashboardBreadcrumb(label: 'الرئيسية', id: 'overview');
  const entityManagement = DashboardBreadcrumb(label: 'إدارة الكيانات');

  if (selectedNavigationId == 'network-review') {
    return const [
      home,
      entityManagement,
      DashboardBreadcrumb(label: 'مراجعة الشبكات'),
    ];
  }

  if (selectedNavigationId == 'networks-directory') {
    if (isTrashView && !isNetworkDetails) {
      return const [
        home,
        entityManagement,
        DashboardBreadcrumb(label: 'سلة المحذوفات'),
      ];
    }

    if (isNetworkDetails) {
      final title = networkName?.trim();
      return [
        home,
        entityManagement,
        const DashboardBreadcrumb(
          label: 'دليل الشبكات',
          id: 'networks-directory',
        ),
        DashboardBreadcrumb(
          label: title == null || title.isEmpty ? 'تفاصيل الشبكة' : title,
        ),
      ];
    }

    return const [
      home,
      entityManagement,
      DashboardBreadcrumb(label: 'دليل الشبكات'),
    ];
  }

  return const [DashboardBreadcrumb(label: 'الرئيسية')];
}
