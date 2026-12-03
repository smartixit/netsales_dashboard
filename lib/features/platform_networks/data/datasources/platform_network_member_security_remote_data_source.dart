import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_security_entity.dart';

abstract interface class PlatformNetworkMemberSecurityRemoteDataSource {
  Future<List<PlatformSecuritySessionEntity>> getSessions(int networkId, int userId);
  Future<List<PlatformSecurityDeviceEntity>> getDevices(int networkId, int userId);
  Future<List<PlatformSecurityBanEntity>> getUserBans(int networkId, int userId);

  Future<OperationResult<void>> terminateSession({required int networkId, required int userId, required int sessionId});
  Future<OperationResult<void>> banUser({
    required int networkId,
    required int userId,
    required String banType,
    required String reason,
    String? endAt,
  });
  Future<OperationResult<void>> banDevice({
    required int networkId,
    required int userId,
    required int deviceId,
    required String banType,
    required String reason,
    String? endAt,
  });
  Future<OperationResult<void>> unbanUser({required int networkId, required int userId, required int banId});
  Future<OperationResult<void>> unbanDevice({required int networkId, required int userId, required int banId});
}
