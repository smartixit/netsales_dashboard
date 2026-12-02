import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/routing/app_routes.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';

/// Protects the platform POS directory independently from the platform shell.
class PlatformPosDirectoryGuard extends GetMiddleware {
  @override
  int? get priority => 3;

  @override
  RouteSettings? redirect(String? route) {
    if (!PermissionService.to.canPlatform(AppPermissions.posView)) {
      return const RouteSettings(name: AppRoutes.unauthorized);
    }

    return null;
  }
}
