import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/core/enums/role_scope.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';

void main() {
  final service = PermissionService.to;

  setUp(() => service.clear());
  tearDown(() => service.clear());

  group('PermissionService platform scope isolation', () {
    test('platform permissions never satisfy workspace permission checks', () {
      service.updateAccess(
        roleKey: 'SUPER_ADMIN',
        permissions: const ['dashboard.view', 'networks.view'],
        isPlatformContext: true,
      );

      expect(service.canPlatform('dashboard.view'), isTrue);
      expect(service.canPlatform('networks.view'), isTrue);
      expect(service.can('networks.view'), isFalse);
      expect(service.hasWorkspaceContext, isFalse);
    });

    test('workspace binding clears platform access and uses tenant permissions', () {
      service.updateAccess(
        roleKey: 'SUPER_ADMIN',
        permissions: const ['dashboard.view', 'networks.view'],
        isPlatformContext: true,
      );

      service.setWorkspaceContext(
        scope: RoleScope.network,
        tenantId: 17,
        roleKey: 'NETWORK_OWNER',
        permissions: const ['networks.view', 'networks.approve'],
      );

      expect(service.canPlatform('dashboard.view'), isFalse);
      expect(service.canPlatform('networks.approve'), isFalse);
      expect(service.can('networks.view'), isTrue);
      expect(service.can('networks.approve'), isTrue);
      expect(service.can('billing.view'), isFalse);
    });

    test('platform checks require an explicitly bound active platform session', () {
      service.updateAccess(
        roleKey: 'SUPER_ADMIN',
        permissions: const ['dashboard.view'],
      );

      expect(service.canPlatform('dashboard.view'), isFalse);
      expect(service.canPlatformAny(const ['dashboard.view']), isFalse);

      service.updateAccess(
        roleKey: 'SUPER_ADMIN',
        permissions: const ['dashboard.view'],
        isPlatformContext: true,
      );

      expect(service.canPlatformAny(const ['missing', 'dashboard.view']), isTrue);
      expect(service.canPlatformAll(const ['dashboard.view']), isTrue);
      expect(service.canPlatformAll(const ['dashboard.view', 'missing']), isFalse);
    });

    test('clear removes both platform and workspace capabilities', () {
      service.updateAccess(
        roleKey: 'SUPER_ADMIN',
        permissions: const ['dashboard.view'],
        isPlatformContext: true,
      );
      service.clear();

      expect(service.canPlatform('dashboard.view'), isFalse);
      expect(service.can('networks.view'), isFalse);
      expect(service.permissions, isEmpty);
    });
  });
}
