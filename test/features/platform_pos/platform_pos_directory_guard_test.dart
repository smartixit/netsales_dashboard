import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/routing/app_routes.dart';
import 'package:netsales_dashboard/core/routing/middlewares/platform_pos_directory_guard.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';

void main() {
  final permissions = PermissionService.to;
  final guard = PlatformPosDirectoryGuard();

  setUp(permissions.clear);
  tearDown(permissions.clear);

  test('rejects when pos.view is absent', () {
    permissions.updateAccess(
      roleKey: AppRoles.supportAgent,
      permissions: const [AppPermissions.dashboardView],
      isPlatformContext: true,
    );

    expect(
      guard.redirect(AppRoutes.platformPos)?.name,
      AppRoutes.unauthorized,
    );
  });

  test('allows the directory with the platform pos.view grant', () {
    permissions.updateAccess(
      roleKey: AppRoles.supportAgent,
      permissions: const [
        AppPermissions.dashboardView,
        AppPermissions.posView,
      ],
      isPlatformContext: true,
    );

    expect(guard.redirect(AppRoutes.platformPos), isNull);
  });

  test('rejects workspace-scoped pos.view', () {
    permissions.updateAccess(
      roleKey: AppRoles.posAgent,
      permissions: const [AppPermissions.posView],
      isPlatformContext: false,
    );

    expect(
      guard.redirect(AppRoutes.platformPos)?.name,
      AppRoutes.unauthorized,
    );
  });
}
