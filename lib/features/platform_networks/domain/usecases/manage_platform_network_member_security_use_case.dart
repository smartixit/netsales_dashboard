import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_security_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_member_security_repository.dart';

class ManagePlatformNetworkMemberSecurityUseCase {
  const ManagePlatformNetworkMemberSecurityUseCase(this._repository);

  final PlatformNetworkMemberSecurityRepository _repository;

  Future<List<PlatformSecuritySessionEntity>> getSessions(int userId) =>
      _repository.getSessions(userId);

  Future<List<PlatformSecurityDeviceEntity>> getDevices(int userId) =>
      _repository.getDevices(userId);

  Future<List<PlatformSecurityBanEntity>> getUserBans(int userId) =>
      _repository.getUserBans(userId);

  Future<OperationResult<void>> terminateSession(int sessionId) =>
      _repository.terminateSession(sessionId);

  Future<OperationResult<void>> banUser({
    required int userId,
    required String banType,
    required String reason,
    String? endAt,
  }) => _repository.banUser(
    userId: userId,
    banType: banType,
    reason: reason,
    endAt: endAt,
  );

  Future<OperationResult<void>> banDevice({
    required int deviceId,
    required String banType,
    required String reason,
    String? endAt,
  }) => _repository.banDevice(
    deviceId: deviceId,
    banType: banType,
    reason: reason,
    endAt: endAt,
  );

  Future<OperationResult<void>> unbanUser(int banId) =>
      _repository.unbanUser(banId);

  Future<OperationResult<void>> unbanDevice(int banId) =>
      _repository.unbanDevice(banId);
}
