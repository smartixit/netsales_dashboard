import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_breadcrumbs.dart';

void main() {
  group('buildPlatformDashboardBreadcrumbs', () {
    test('does not render a redundant breadcrumb on the overview', () {
      final breadcrumbs = buildPlatformDashboardBreadcrumbs(
        selectedNavigationId: 'overview',
        isNetworkDetails: false,
      );

      expect(breadcrumbs, isEmpty);
    });

    test('does not render a home button on the network directory', () {
      final breadcrumbs = buildPlatformDashboardBreadcrumbs(
        selectedNavigationId: 'networks-directory',
        isNetworkDetails: false,
      );

      expect(breadcrumbs, isEmpty);
    });

    test('does not render a home button on the review workspace', () {
      final breadcrumbs = buildPlatformDashboardBreadcrumbs(
        selectedNavigationId: 'network-review',
        isNetworkDetails: false,
      );

      expect(breadcrumbs, isEmpty);
    });

    test('shows the directory parent when viewing a network dossier', () {
      final breadcrumbs = buildPlatformDashboardBreadcrumbs(
        selectedNavigationId: 'networks-directory',
        isNetworkDetails: true,
        networkName: 'شبكة الأفق',
      );

      expect(breadcrumbs, hasLength(2));
      expect(breadcrumbs.first.label, 'دليل الشبكات');
      expect(breadcrumbs.first.id, 'networks-directory');
      expect(breadcrumbs.last.label, 'شبكة الأفق');
      expect(breadcrumbs.last.id, isNull);
    });

    test('uses a safe dossier title when the network name is unavailable', () {
      final breadcrumbs = buildPlatformDashboardBreadcrumbs(
        selectedNavigationId: 'networks-directory',
        isNetworkDetails: true,
      );

      expect(breadcrumbs.last.label, 'ملف الشبكة');
    });

    test('shows the directory parent when viewing the archive', () {
      final breadcrumbs = buildPlatformDashboardBreadcrumbs(
        selectedNavigationId: 'networks-directory',
        isNetworkDetails: false,
        isTrashView: true,
      );

      expect(breadcrumbs, hasLength(2));
      expect(breadcrumbs.first.label, 'دليل الشبكات');
      expect(breadcrumbs.first.id, 'networks-directory');
      expect(breadcrumbs.last.label, 'سلة المحذوفات');
      expect(breadcrumbs.last.id, isNull);
    });
  });
}
