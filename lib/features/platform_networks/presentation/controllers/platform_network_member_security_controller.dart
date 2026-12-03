import 'package:get/get.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/exceptions/app_exception.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_security_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/manage_platform_network_member_security_use_case.dart';

class PlatformNetworkMemberSecurityController extends GetxController {
  PlatformNetworkMemberSecurityController(this._manageSecurity);

  final ManagePlatformNetworkMemberSecurityUseCase _manageSecurity;
  final PermissionService _permissions = PermissionService.to;

  final Rxn<PlatformNetworkMemberEntity> selectedMember =
      Rxn<PlatformNetworkMemberEntity>();
  final RxList<PlatformSecuritySessionEntity> sessions =
      <PlatformSecuritySessionEntity>[].obs;
  final RxList<PlatformSecurityDeviceEntity> devices =
      <PlatformSecurityDeviceEntity>[].obs;
  final RxList<PlatformSecurityBanEntity> userBans =
      <PlatformSecurityBanEntity>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isProcessing = false.obs;
  final RxnString errorMessage = RxnString();
  final RxnString operationMessage = RxnString();
  final RxnString operationError = RxnString();

  int _requestGeneration = 0;

  bool get canViewSessions =>
      _permissions.canPlatform(AppPermissions.authViewSessions);
  bool get canViewDevices =>
      _permissions.canPlatform(AppPermissions.authViewDevices);
  bool get canViewUserBans => canViewSessions;
  bool get canViewAnySecurity => canViewSessions || canViewDevices;
  bool get canBanUser =>
      _permissions.canPlatform(AppPermissions.authBanUser);
  bool get canBanDevice =>
      _permissions.canPlatform(AppPermissions.authBanDevice);
  bool get canUnbanUser =>
      _permissions.canPlatform(AppPermissions.authUnbanUser);
  bool get canUnbanDevice =>
      _permissions.canPlatform(AppPermissions.authUnbanDevice);
  bool get canTerminateSession =>
      _permissions.canPlatform(AppPermissions.authTerminateSession);

  Future<void> load(PlatformNetworkMemberEntity member) async {
    if (!canViewAnySecurity || isClosed) return;

    final generation = ++_requestGeneration;
    selectedMember.value = member;
    sessions.clear();
    devices.clear();
    userBans.clear();
    errorMessage.value = null;
    operationError.value = null;
    operationMessage.value = null;
    isLoading.value = true;

    try {
      final results = await Future.wait<dynamic>([
        if (canViewSessions) _manageSecurity.getSessions(member.userId),
        if (canViewDevices) _manageSecurity.getDevices(member.userId),
        if (canViewUserBans) _manageSecurity.getUserBans(member.userId),
      ]);

      if (isClosed ||
          generation != _requestGeneration ||
          selectedMember.value?.userId != member.userId) {
        return;
      }

      var index = 0;
      if (canViewSessions) {
        sessions.assignAll(
          results[index++] as List<PlatformSecuritySessionEntity>,
        );
      }
      if (canViewDevices) {
        devices.assignAll(
          results[index++] as List<PlatformSecurityDeviceEntity>,
        );
      }
      if (canViewUserBans) {
        userBans.assignAll(
          results[index++] as List<PlatformSecurityBanEntity>,
        );
      }
    } catch (error) {
      if (!isClosed && generation == _requestGeneration) {
        errorMessage.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تحميل سجل الأمان للمستخدم.',
        );
      }
    } finally {
      if (!isClosed && generation == _requestGeneration) {
        isLoading.value = false;
      }
    }
  }

  Future<void> refresh() async {
    final member = selectedMember.value;
    if (member == null || isLoading.value || isProcessing.value) return;
    await load(member);
  }

  Future<void> terminateSession(PlatformSecuritySessionEntity session) async {
    if (!canTerminateSession || isProcessing.value) return;
    await _runOperation(
      () => _manageSecurity.terminateSession(session.id),
    );
  }

  Future<void> banSelectedUser({
    required String banType,
    required String reason,
    String? endAt,
  }) async {
    final member = selectedMember.value;
    if (member == null ||
        !canBanUser ||
        isProcessing.value ||
        !_validBanInput(banType, reason, endAt)) {
      return;
    }

    await _runOperation(
      () => _manageSecurity.banUser(
        userId: member.userId,
        banType: banType,
        reason: reason.trim(),
        endAt: endAt,
      ),
    );
  }

  Future<void> banDevice(
    PlatformSecurityDeviceEntity device, {
    required String banType,
    required String reason,
    String? endAt,
  }) async {
    if (!canBanDevice ||
        isProcessing.value ||
        device.status == 'BANNED' ||
        device.bans.any((ban) => ban.isActive) ||
        !_validBanInput(banType, reason, endAt)) {
      return;
    }

    await _runOperation(
      () => _manageSecurity.banDevice(
        deviceId: device.id,
        banType: banType,
        reason: reason.trim(),
        endAt: endAt,
      ),
    );
  }

  Future<void> unbanUser(PlatformSecurityBanEntity ban) async {
    if (!canUnbanUser ||
        !ban.isActive ||
        ban.userId == null ||
        isProcessing.value) {
      return;
    }

    await _runOperation(() => _manageSecurity.unbanUser(ban.id));
  }

  Future<void> unbanDevice(PlatformSecurityBanEntity ban) async {
    if (!canUnbanDevice ||
        !ban.isActive ||
        ban.deviceId == null ||
        isProcessing.value) {
      return;
    }

    await _runOperation(() => _manageSecurity.unbanDevice(ban.id));
  }

  bool _validBanInput(String type, String reason, String? endAt) {
    if (type != 'PERMANENT' && type != 'TEMPORARY') return false;
    if (reason.trim().length < 3 || reason.trim().length > 255) return false;
    if (type == 'TEMPORARY' && (endAt == null || endAt.trim().isEmpty)) {
      return false;
    }
    return true;
  }

  Future<void> _runOperation(
    Future<dynamic> Function() operation,
  ) async {
    final member = selectedMember.value;
    if (member == null || isProcessing.value) return;

    try {
      isProcessing.value = true;
      operationError.value = null;
      operationMessage.value = null;
      final result = await operation();
      if (isClosed || selectedMember.value?.userId != member.userId) return;
      operationMessage.value = result.message;
      await load(member);
    } catch (error) {
      if (!isClosed) {
        operationError.value = AppException.sanitizeMessage(
          error,
          fallback: 'تعذر تنفيذ العملية الأمنية.',
        );
      }
    } finally {
      if (!isClosed) isProcessing.value = false;
    }
  }

  void clear() {
    _requestGeneration++;
    selectedMember.value = null;
    sessions.clear();
    devices.clear();
    userBans.clear();
    errorMessage.value = null;
    operationMessage.value = null;
    operationError.value = null;
    isLoading.value = false;
    isProcessing.value = false;
  }

  @override
  void onClose() {
    _requestGeneration++;
    super.onClose();
  }
}
