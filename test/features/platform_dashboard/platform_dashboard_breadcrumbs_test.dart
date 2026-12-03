import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_breadcrumbs.dart';

void main() {
  group('buildPlatformDashboardBreadcrumbs', () {
    test('shows only the current breadcrumb on overview', () {
      final breadcrumbs = buildPlatformDashboardBreadcrumbs(
        selectedNavigationId: 'overview',
        isNetworkDetails: false,
      );

      expect(breadcrumbs, hasLength(1));
      expect(breadcrumbs.single.label, 'الرئيسية');
      expect(breadcrumbs.single.id, isNull);
    });

    test('builds the network directory hierarchy', () {
      final breadcrumbs = buildPlatformDashboardBreadcrumbs(
        selectedNavigationId: 'networks-directory',
        isNetworkDetails: false,
      );

      expect(breadcrumbs.map((item) => item.label), [
        'الرئيسية',
        'إدارة الكيانات',
        'دليل الشبكات',
      ]);
      expect(breadcrumbs.first.id, 'overview');
      expect(breadcrumbs.last.id, isNull);
    });

    test('shows the archive as the current directory location', () {
      final breadcrumbs = buildPlatformDashboardBreadcrumbs(
        selectedNavigationId: 'networks-directory',
        isNetworkDetails: false,
        isTrashView: true,
      );

      expect(breadcrumbs.map((item) => item.label), [
        'الرئيسية',
        'إدارة الكيانات',
        'سلة المحذوفات',
      ]);
      expect(breadcrumbs.last.id, isNull);
    });

    test('makes the directory parent actionable from network details', () {
      final breadcrumbs = buildPlatformDashboardBreadcrumbs(
        selectedNavigationId: 'networks-directory',
        isNetworkDetails: true,
        networkName: 'شبكة الأفق',
      );

      expect(breadcrumbs, hasLength(4));
      expect(breadcrumbs[2].id, 'networks-directory');
      expect(breadcrumbs.last.label, 'شبكة الأفق');
      expect(breadcrumbs.last.id, isNull);
    });

    test('uses a safe title when the network name is unavailable', () {
      final breadcrumbs = buildPlatformDashboardBreadcrumbs(
        selectedNavigationId: 'networks-directory',
        isNetworkDetails: true,
      );

      expect(breadcrumbs.last.label, 'تفاصيل الشبكة');
    });

    test('builds the review hierarchy', () {
      final breadcrumbs = buildPlatformDashboardBreadcrumbs(
        selectedNavigationId: 'network-review',
        isNetworkDetails: false,
      );

      expect(breadcrumbs.map((item) => item.label), [
        'الرئيسية',
        'إدارة الكيانات',
        'مراجعة الشبكات',
      ]);
      expect(breadcrumbs.last.id, isNull);
    });
  });
}
