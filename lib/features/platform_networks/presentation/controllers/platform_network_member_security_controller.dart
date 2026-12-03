import 'package:get/get.dart';
import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/core/entities/operation_result.dart';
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
  final RxString selectedSection = 'sessions'.obs;
  final RxString banTypeDraft = 'PERMANENT'.obs;
  final Rxn<DateTime> banEndAtDraft = Rxn<DateTime>();
  final RxString banReasonDraft = ''.obs;
  final TextEditingController banReasonController = TextEditingController();

  int _requestGeneration = 0;

  bool get canViewSessions =>
      _permissions.canPlatform(AppPermissions.authViewSessions);
  bool get canViewDevices =>
      _permissions.canPlatform(AppPermissions.authViewDevices);
  bool get canViewUserBans => canViewSessions;
  bool get canViewAnySecurity => canViewSessions || canViewDevices;
  bool get canManageSecurity =>
      canViewAnySecurity ||
      canBanUser ||
      canBanDevice ||
      canUnbanUser ||
      canUnbanDevice ||
      canTerminateSession;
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
  bool get canBanSelectedUser {
    final member = selectedMember.value;
    return canBanUser &&
        member?.userStatus == 'ACTIVE' &&
        !userBans.any((ban) => ban.isActive) &&
        !isProcessing.value;
  }

  Future<void> load(
    PlatformNetworkMemberEntity member, {
    bool preserveOperationFeedback = false,
  }) async {
    if (isClosed) return;

    final generation = ++_requestGeneration;
    selectedMember.value = member;
    sessions.clear();
    devices.clear();
    userBans.clear();
    errorMessage.value = null;
    if (!preserveOperationFeedback) {
      operationError.value = null;
      operationMessage.value = null;
    }
    if (!canViewSessions && canViewDevices) {
      selectedSection.value = 'devices';
    } else if (!canViewSessions && canViewUserBans) {
      selectedSection.value = 'bans';
    } else if (canViewSessions) {
      selectedSection.value = 'sessions';
    }
    isLoading.value = canViewAnySecurity;
    if (!canViewAnySecurity) return;

    try {
      final results = await Future.wait<dynamic>([
        if (canViewSessions)
          _manageSecurity.getSessions(member.networkId, member.userId),
        if (canViewDevices)
          _manageSecurity.getDevices(member.networkId, member.userId),
        if (canViewUserBans)
          _manageSecurity.getUserBans(member.networkId, member.userId),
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

  Future<void> reloadSecurityProfile() async {
    final member = selectedMember.value;
    if (member == null || isLoading.value || isProcessing.value) return;
    await load(member);
  }

  void beginBanDraft() {
    banReasonController.clear();
    banReasonDraft.value = '';
    banTypeDraft.value = 'PERMANENT';
    banEndAtDraft.value = null;
  }

  void setBanReasonDraft(String value) {
    banReasonDraft.value = value;
  }

  void setBanTypeDraft(String value) {
    if (value != 'PERMANENT' && value != 'TEMPORARY') return;
    banTypeDraft.value = value;
    if (value == 'PERMANENT') banEndAtDraft.value = null;
  }

  void setBanEndAtDraft(DateTime? value) {
    banEndAtDraft.value = value;
  }

  String? get banEndAtDraftValue {
    final value = banEndAtDraft.value;
    if (value == null) return null;
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }

  bool get isBanDraftValid =>
      banReasonDraft.value.trim().length >= 3 &&
      banReasonDraft.value.trim().length <= 255 &&
      (banTypeDraft.value == 'PERMANENT' ||
          (banTypeDraft.value == 'TEMPORARY' &&
              banEndAtDraft.value?.isAfter(DateTime.now()) == true));

  void selectSection(String value) {
    final allowed = switch (value) {
      'sessions' => canViewSessions,
      'devices' => canViewDevices,
      'bans' => canViewUserBans || canViewDevices || canBanUser || canUnbanUser,
      _ => false,
    };
    if (allowed && !isProcessing.value) selectedSection.value = value;
  }

  Future<void> terminateSession(PlatformSecuritySessionEntity session) async {
    if (!canTerminateSession || session.isCurrent || isProcessing.value) return;
    final member = selectedMember.value;
    if (member == null) return;
    await _runOperation(
      () => _manageSecurity.terminateSession(
        networkId: member.networkId,
        userId: member.userId,
        sessionId: session.id,
      ),
    );
  }

  Future<void> banSelectedUser({
    required String banType,
    required String reason,
    String? endAt,
  }) async {
    final member = selectedMember.value;
    if (member == null ||
        !canBanSelectedUser ||
        !_validBanInput(banType, reason, endAt)) {
      return;
    }

    await _runOperation(
      () => _manageSecurity.banUser(
        networkId: member.networkId,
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
    final member = selectedMember.value;
    if (member == null ||
        !canBanDevice ||
        isProcessing.value ||
        device.status == 'BANNED' ||
        device.bans.any((ban) => ban.isActive) ||
        !_validBanInput(banType, reason, endAt)) {
      return;
    }

    await _runOperation(
      () => _manageSecurity.banDevice(
        networkId: member.networkId,
        userId: member.userId,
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

    final member = selectedMember.value;
    if (member == null) return;
    await _runOperation(
      () => _manageSecurity.unbanUser(
        networkId: member.networkId,
        userId: member.userId,
        banId: ban.id,
      ),
    );
  }

  Future<void> unbanDevice(PlatformSecurityBanEntity ban) async {
    if (!canUnbanDevice ||
        !ban.isActive ||
        ban.deviceId == null ||
        isProcessing.value) {
      return;
    }

    final member = selectedMember.value;
    if (member == null) return;
    await _runOperation(
      () => _manageSecurity.unbanDevice(
        networkId: member.networkId,
        userId: member.userId,
        banId: ban.id,
      ),
    );
  }

  bool _validBanInput(String type, String reason, String? endAt) {
    if (type != 'PERMANENT' && type != 'TEMPORARY') return false;
    if (reason.trim().length < 3 || reason.trim().length > 255) return false;
    if (type == 'TEMPORARY' &&
        (endAt == null ||
            DateTime.tryParse(endAt)?.isAfter(DateTime.now()) != true)) {
      return false;
    }
    return true;
  }

  Future<void> _runOperation(
    Future<OperationResult<void>> Function() operation,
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
      await load(member, preserveOperationFeedback: true);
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
    selectedSection.value = 'sessions';
    beginBanDraft();
    isLoading.value = false;
    isProcessing.value = false;
  }

  @override
  void onClose() {
    _requestGeneration++;
    banReasonController.dispose();
    super.onClose();
  }
}
