import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/enums/role_scope.dart';
import 'package:netsales_dashboard/core/routing/app_routes.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';
import 'package:netsales_dashboard/core/services/session_service.dart';

class PlatformDashboardGuard extends GetMiddleware {
  @override
  int? get priority => 2;

  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<SessionService>() ||
        !SessionService.to.isAuthenticated) {
      return const RouteSettings(name: AppRoutes.login);
    }
    if (SessionService.to.isAccessBlocked) {
      return const RouteSettings(name: AppRoutes.unauthorized);
    }
    if (!SessionService.to.isSessionVerified) {
      return const RouteSettings(name: AppRoutes.initial);
    }
    if (SessionService.to.mustChangePassword) {
      return const RouteSettings(name: AppRoutes.resetPassword);
    }
    final user = SessionService.to.currentUser;
    if (user?.isPlatformUser != true ||
        user?.isActive != true ||
        user?.roleScope != RoleScope.platform) {
      return const RouteSettings(name: AppRoutes.unauthorized);
    }
    if (!PermissionService.to.canPlatform(AppPermissions.dashboardView)) {
      return const RouteSettings(name: AppRoutes.unauthorized);
    }
    return null;
  }
}
