import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_member_security_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_security_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_member_security_repository.dart';

class PlatformNetworkMemberSecurityRepositoryImpl
    implements PlatformNetworkMemberSecurityRepository {
  const PlatformNetworkMemberSecurityRepositoryImpl(this._remote);

  final PlatformNetworkMemberSecurityRemoteDataSource _remote;

  @override
  Future<List<PlatformSecuritySessionEntity>> getSessions(int networkId, int userId) =>
      _remote.getSessions(networkId, userId);

  @override
  Future<List<PlatformSecurityDeviceEntity>> getDevices(int networkId, int userId) =>
      _remote.getDevices(networkId, userId);

  @override
  Future<List<PlatformSecurityBanEntity>> getUserBans(int networkId, int userId) =>
      _remote.getUserBans(networkId, userId);

  @override
  Future<OperationResult<void>> terminateSession({
    required int networkId,
    required int userId,
    required int sessionId,
  }) => _remote.terminateSession(
    networkId: networkId,
    userId: userId,
    sessionId: sessionId,
  );

  @override
  Future<OperationResult<void>> banUser({
    required int networkId,
    required int userId,
    required String banType,
    required String reason,
    String? endAt,
  }) => _remote.banUser(
    networkId: networkId,
    userId: userId,
    banType: banType,
    reason: reason,
    endAt: endAt,
  );

  @override
  Future<OperationResult<void>> banDevice({
    required int networkId,
    required int userId,
    required int deviceId,
    required String banType,
    required String reason,
    String? endAt,
  }) => _remote.banDevice(
    networkId: networkId,
    userId: userId,
    deviceId: deviceId,
    banType: banType,
    reason: reason,
    endAt: endAt,
  );

  @override
  Future<OperationResult<void>> unbanUser({
    required int networkId,
    required int userId,
    required int banId,
  }) => _remote.unbanUser(
    networkId: networkId,
    userId: userId,
    banId: banId,
  );

  @override
  Future<OperationResult<void>> unbanDevice({
    required int networkId,
    required int userId,
    required int banId,
  }) => _remote.unbanDevice(
    networkId: networkId,
    userId: userId,
    banId: banId,
  );
}
