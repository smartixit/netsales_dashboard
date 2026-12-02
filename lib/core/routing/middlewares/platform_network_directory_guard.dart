import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/routing/app_routes.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';

/// Protects the network directory independently from the platform shell.
///
/// PlatformDashboardGuard validates the authenticated PLATFORM identity and
/// dashboard access; this guard validates the module-level network read grant.
class PlatformNetworkDirectoryGuard extends GetMiddleware {
  @override
  int? get priority => 3;

  @override
  RouteSettings? redirect(String? route) {
    if (!PermissionService.to.canPlatform(AppPermissions.networksView)) {
      return const RouteSettings(name: AppRoutes.unauthorized);
    }

    return null;
  }
}
