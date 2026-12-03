import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_security_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_member_security_repository.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/manage_platform_network_member_security_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_member_security_controller.dart';

void main() {
  final permissions = PermissionService.instance;

  setUp(() => permissions.clear());
  tearDown(() => permissions.clear());

  test('loads only authorized devices and chooses the first readable section', () async {
    permissions.updateAccess(
      roleKey: AppRoles.superAdmin,
      permissions: const [AppPermissions.authViewDevices],
      isPlatformContext: true,
    );
    final repository = _FakeSecurityRepository();
    final controller = PlatformNetworkMemberSecurityController(
      ManagePlatformNetworkMemberSecurityUseCase(repository),
    );

    await controller.load(_member());

    expect(controller.selectedSection.value, 'devices');
    expect(repository.devicesRequested, isTrue);
    expect(repository.sessionsRequested, isFalse);
    expect(repository.userBansRequested, isFalse);
    expect(controller.devices, hasLength(1));

    controller.onClose();
  });

  test('refuses to terminate the current session even with the permission', () async {
    permissions.updateAccess(
      roleKey: AppRoles.superAdmin,
      permissions: const [AppPermissions.authTerminateSession],
      isPlatformContext: true,
    );
    final repository = _FakeSecurityRepository();
    final controller = PlatformNetworkMemberSecurityController(
      ManagePlatformNetworkMemberSecurityUseCase(repository),
    );
    await controller.load(_member());

    await controller.terminateSession(_session(isCurrent: true));

    expect(repository.terminatedSessionIds, isEmpty);
    controller.onClose();
  });

  test('passes network identity into member ban and retains success feedback after reload', () async {
    permissions.updateAccess(
      roleKey: AppRoles.superAdmin,
      permissions: const [AppPermissions.authBanUser],
      isPlatformContext: true,
    );
    final repository = _FakeSecurityRepository();
    final controller = PlatformNetworkMemberSecurityController(
      ManagePlatformNetworkMemberSecurityUseCase(repository),
    );
    await controller.load(_member());

    await controller.banSelectedUser(
      banType: 'PERMANENT',
      reason: 'Confirmed security incident',
    );

    expect(repository.bannedNetworkId, 73);
    expect(repository.bannedUserId, 420);
    expect(controller.operationMessage.value, 'User ban recorded');

    controller.onClose();
  });

  test('does not allow a global account ban for an inactive network user', () async {
    permissions.updateAccess(
      roleKey: AppRoles.superAdmin,
      permissions: const [AppPermissions.authBanUser],
      isPlatformContext: true,
    );
    final repository = _FakeSecurityRepository();
    final controller = PlatformNetworkMemberSecurityController(
      ManagePlatformNetworkMemberSecurityUseCase(repository),
    );

    await controller.load(_member(userStatus: 'INACTIVE'));
    expect(controller.canBanSelectedUser, isFalse);

    await controller.banSelectedUser(
      banType: 'PERMANENT',
      reason: 'Security review',
    );

    expect(repository.bannedUserId, isNull);
    controller.onClose();
  });

  test('temporary ban draft requires a future expiry and a valid reason', () {
    permissions.updateAccess(
      roleKey: AppRoles.superAdmin,
      permissions: const [AppPermissions.authBanUser],
      isPlatformContext: true,
    );
    final controller = PlatformNetworkMemberSecurityController(
      ManagePlatformNetworkMemberSecurityUseCase(_FakeSecurityRepository()),
    );

    controller.beginBanDraft();
    controller.setBanTypeDraft('TEMPORARY');
    controller.setBanReasonDraft('Valid security reason');
    controller.setBanEndAtDraft(DateTime(2020, 1, 1));
    expect(controller.isBanDraftValid, isFalse);

    controller.setBanEndAtDraft(DateTime.now().add(const Duration(days: 2)));
    expect(controller.isBanDraftValid, isTrue);

    controller.setBanReasonDraft('no');
    expect(controller.isBanDraftValid, isFalse);

    controller.onClose();
  });

  test('user ban history reads remain tied to the backend view-sessions grant', () async {
    permissions.updateAccess(
      roleKey: AppRoles.superAdmin,
      permissions: const [AppPermissions.authUnbanUser],
      isPlatformContext: true,
    );
    final repository = _FakeSecurityRepository();
    final controller = PlatformNetworkMemberSecurityController(
      ManagePlatformNetworkMemberSecurityUseCase(repository),
    );
    await controller.load(_member());

    expect(controller.canViewUserBans, isFalse);
    expect(repository.userBansRequested, isFalse);

    controller.onClose();
  });
}

PlatformNetworkMemberEntity _member({String userStatus = 'ACTIVE'}) => PlatformNetworkMemberEntity(
  id: 91,
  networkId: 73,
  userId: 420,
  roleId: 12,
  status: 'ACTIVE',
  statusLabel: 'نشط',
  isOwner: false,
  userName: 'Network Member',
  phoneNumber: '777000420',
  email: null,
  userStatus: userStatus,
  roleName: 'مستخدم الشبكة',
  roleKey: 'NETWORK_USER',
  createdAt: '2026-12-03 10:00:00',
);

PlatformSecuritySessionEntity _session({bool isCurrent = false}) =>
    PlatformSecuritySessionEntity(
      id: 8,
      status: 'ACTIVE',
      statusLabel: 'نشطة',
      isCurrent: isCurrent,
      ipAddress: null,
      userAgent: null,
      deviceUuid: null,
      loggedAt: null,
      lastActivityAt: null,
      expiresAt: null,
    );

class _FakeSecurityRepository implements PlatformNetworkMemberSecurityRepository {
  bool sessionsRequested = false;
  bool devicesRequested = false;
  bool userBansRequested = false;
  final List<int> terminatedSessionIds = [];
  int? bannedNetworkId;
  int? bannedUserId;

  @override
  Future<List<PlatformSecuritySessionEntity>> getSessions(
    int networkId,
    int userId,
  ) async {
    sessionsRequested = true;
    return [_session()];
  }

  @override
  Future<List<PlatformSecurityDeviceEntity>> getDevices(
    int networkId,
    int userId,
  ) async {
    devicesRequested = true;
    return const [
      PlatformSecurityDeviceEntity(
        id: 3,
        uuid: 'device-3',
        name: 'Windows Device',
        type: 'WINDOWS',
        typeLabel: 'ويندوز',
        status: 'ACTIVE',
        statusLabel: 'نشط',
        isPrimary: true,
        lastUsedAt: null,
        bans: [],
      ),
    ];
  }

  @override
  Future<List<PlatformSecurityBanEntity>> getUserBans(
    int networkId,
    int userId,
  ) async {
    userBansRequested = true;
    return const [];
  }

  @override
  Future<OperationResult<void>> terminateSession({
    required int networkId,
    required int userId,
    required int sessionId,
  }) async {
    terminatedSessionIds.add(sessionId);
    return const OperationResult<void>(message: 'Session terminated');
  }

  @override
  Future<OperationResult<void>> banUser({
    required int networkId,
    required int userId,
    required String banType,
    required String reason,
    String? endAt,
  }) async {
    bannedNetworkId = networkId;
    bannedUserId = userId;
    return const OperationResult<void>(message: 'User ban recorded');
  }

  @override
  Future<OperationResult<void>> banDevice({
    required int networkId,
    required int userId,
    required int deviceId,
    required String banType,
    required String reason,
    String? endAt,
  }) async => const OperationResult<void>(message: 'Device ban recorded');

  @override
  Future<OperationResult<void>> unbanUser({
    required int networkId,
    required int userId,
    required int banId,
  }) async => const OperationResult<void>(message: 'User ban lifted');

  @override
  Future<OperationResult<void>> unbanDevice({
    required int networkId,
    required int userId,
    required int banId,
  }) async => const OperationResult<void>(message: 'Device ban lifted');
}
