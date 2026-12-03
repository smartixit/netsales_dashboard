import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_security_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_member_security_repository.dart';

class ManagePlatformNetworkMemberSecurityUseCase {
  const ManagePlatformNetworkMemberSecurityUseCase(this._repository);

  final PlatformNetworkMemberSecurityRepository _repository;

  Future<List<PlatformSecuritySessionEntity>> getSessions(int networkId, int userId) =>
      _repository.getSessions(networkId, userId);

  Future<List<PlatformSecurityDeviceEntity>> getDevices(int networkId, int userId) =>
      _repository.getDevices(networkId, userId);

  Future<List<PlatformSecurityBanEntity>> getUserBans(int networkId, int userId) =>
      _repository.getUserBans(networkId, userId);

  Future<OperationResult<void>> terminateSession({
    required int networkId,
    required int userId,
    required int sessionId,
  }) => _repository.terminateSession(
    networkId: networkId,
    userId: userId,
    sessionId: sessionId,
  );

  Future<OperationResult<void>> banUser({
    required int networkId,
    required int userId,
    required String banType,
    required String reason,
    String? endAt,
  }) => _repository.banUser(
    networkId: networkId,
    userId: userId,
    banType: banType,
    reason: reason,
    endAt: endAt,
  );

  Future<OperationResult<void>> banDevice({
    required int networkId,
    required int userId,
    required int deviceId,
    required String banType,
    required String reason,
    String? endAt,
  }) => _repository.banDevice(
    networkId: networkId,
    userId: userId,
    deviceId: deviceId,
    banType: banType,
    reason: reason,
    endAt: endAt,
  );

  Future<OperationResult<void>> unbanUser({
    required int networkId,
    required int userId,
    required int banId,
  }) => _repository.unbanUser(
    networkId: networkId,
    userId: userId,
    banId: banId,
  );

  Future<OperationResult<void>> unbanDevice({
    required int networkId,
    required int userId,
    required int banId,
  }) => _repository.unbanDevice(
    networkId: networkId,
    userId: userId,
    banId: banId,
  );
}
