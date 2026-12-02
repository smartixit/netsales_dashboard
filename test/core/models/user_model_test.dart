import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/enums/role_scope.dart';
import 'package:netsales_dashboard/core/models/user_model.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';

void main() {
  final permissions = PermissionService.to;

  setUp(() => permissions.clear());
  tearDown(() => permissions.clear());

  group('UserModel platform role scope', () {
    test('parses PLATFORM from nested RoleResource.scope', () {
      final user = UserModel.fromJson({
        'user_id': 17,
        'status': 'ACTIVE',
        'role': {
          'role_id': 1,
          'role_key': 'SUPER_ADMIN',
          'role_name': 'Super Administrator',
          'scope': 'PLATFORM',
          'status': true,
        },
      });

      expect(user.roleScope, RoleScope.platform);
      expect(user.role?.scope, RoleScope.platform);
      expect(user.isPlatformUser, isTrue);
      expect(user.isActive, isTrue);
    });

    test('uses explicit top-level scope before nested role scope', () {
      final user = UserModel.fromJson({
        'user_id': 18,
        'role_scope': 'NETWORK',
        'role': {
          'role_id': 2,
          'role_key': 'NETWORK_OWNER',
          'role_name': 'Network Owner',
          'scope': 'NETWORK',
          'status': true,
        },
      });

      expect(user.roleScope, RoleScope.network);
      expect(user.role?.scope, RoleScope.network);
    });

    test('enables platform capabilities from parsed scope and server grants', () {
      final user = UserModel.fromJson({
        'user_id': 19,
        'status': 'ACTIVE',
        'role': {
          'role_id': 3,
          'role_key': 'SUPPORT_AGENT',
          'role_name': 'Support Agent',
          'scope': 'PLATFORM',
          'status': true,
        },
      });

      permissions.updateAccess(
        roleKey: user.primaryWorkspaceRoleKey ?? '',
        permissions: const [AppPermissions.dashboardView],
        isPlatformContext: user.isPlatformUser &&
            user.isActive &&
            user.roleScope == RoleScope.platform,
      );

      expect(permissions.canPlatform(AppPermissions.dashboardView), isTrue);
    });

    test('preserves nested scope through local cache serialization', () {
      final source = UserModel.fromJson({
        'user_id': 20,
        'status': 'ACTIVE',
        'role': {
          'role_id': 4,
          'role_key': 'SUPER_ADMIN',
          'role_name': 'Super Administrator',
          'scope': 'PLATFORM',
          'status': true,
        },
      });

      final restored = UserModel.fromJson(source.toJson());

      expect(restored.roleScope, RoleScope.platform);
      expect(restored.role?.scope, RoleScope.platform);
    });
  });
}
