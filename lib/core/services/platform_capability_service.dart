import 'package:netsales_dashboard/core/enums/role_scope.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';
import 'package:netsales_dashboard/core/services/session_service.dart';

/// Reads platform-wide capabilities without binding or mutating tenant context.
///
/// PermissionService remains the source of the server-issued permission set;
/// this service only applies the additional PLATFORM identity boundary.
class PlatformCapabilityService {
  const PlatformCapabilityService();

  bool can(String permission) {
    final user = SessionService.to.currentUser;
    if (user == null ||
        !user.isActive ||
        !user.isPlatformUser ||
        user.roleScope != RoleScope.platform) {
      return false;
    }

    return PermissionService.to.permissions.contains(permission);
  }

  bool canAny(Iterable<String> permissions) {
    return permissions.any(can);
  }

  bool canAll(Iterable<String> permissions) {
    return permissions.every(can);
  }
}
