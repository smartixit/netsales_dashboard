import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_member_security_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_security_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_member_security_repository.dart';

class PlatformNetworkMemberSecurityRepositoryImpl
    implements PlatformNetworkMemberSecurityRepository {
  const PlatformNetworkMemberSecurityRepositoryImpl(this._remote);

  final PlatformNetworkMemberSecurityRemoteDataSource _remote;

  @override
  Future<List<PlatformSecuritySessionEntity>> getSessions(int userId) =>
      _remote.getSessions(userId);

  @override
  Future<List<PlatformSecurityDeviceEntity>> getDevices(int userId) =>
      _remote.getDevices(userId);

  @override
  Future<List<PlatformSecurityBanEntity>> getUserBans(int userId) =>
      _remote.getUserBans(userId);

  @override
  Future<OperationResult<void>> terminateSession(int sessionId) =>
      _remote.terminateSession(sessionId);

  @override
  Future<OperationResult<void>> banUser({
    required int userId,
    required String banType,
    required String reason,
    String? endAt,
  }) => _remote.banUser(
    userId: userId,
    banType: banType,
    reason: reason,
    endAt: endAt,
  );

  @override
  Future<OperationResult<void>> banDevice({
    required int deviceId,
    required String banType,
    required String reason,
    String? endAt,
  }) => _remote.banDevice(
    deviceId: deviceId,
    banType: banType,
    reason: reason,
    endAt: endAt,
  );

  @override
  Future<OperationResult<void>> unbanUser(int banId) =>
      _remote.unbanUser(banId);

  @override
  Future<OperationResult<void>> unbanDevice(int banId) =>
      _remote.unbanDevice(banId);
}
