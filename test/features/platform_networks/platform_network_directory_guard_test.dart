import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/routing/app_routes.dart';
import 'package:netsales_dashboard/core/routing/middlewares/platform_network_directory_guard.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';

void main() {
  final permissions = PermissionService.to;
  final guard = PlatformNetworkDirectoryGuard();

  setUp(() => permissions.clear());
  tearDown(() => permissions.clear());

  test('rejects the directory route when networks.view is absent', () {
    permissions.updateAccess(
      roleKey: AppRoles.supportAgent,
      permissions: const [AppPermissions.dashboardView],
      isPlatformContext: true,
    );

    final redirect = guard.redirect(AppRoutes.platformNetworks);

    expect(redirect?.name, AppRoutes.unauthorized);
  });

  test('allows the directory route only with the platform network read grant',
      () {
    permissions.updateAccess(
      roleKey: AppRoles.supportAgent,
      permissions: const [
        AppPermissions.dashboardView,
        AppPermissions.networksView,
      ],
      isPlatformContext: true,
    );

    expect(guard.redirect(AppRoutes.platformNetworks), isNull);
  });

  test('rejects a workspace permission set even when networks.view is present',
      () {
    permissions.updateAccess(
      roleKey: AppRoles.supportAgent,
      permissions: const [AppPermissions.networksView],
      isPlatformContext: false,
    );

    final redirect = guard.redirect(AppRoutes.platformNetworks);

    expect(redirect?.name, AppRoutes.unauthorized);
  });
}
