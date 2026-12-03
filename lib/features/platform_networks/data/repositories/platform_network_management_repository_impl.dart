import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_networks/data/datasources/platform_network_management_remote_data_source.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_page_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_management_repository.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';

class PlatformNetworkManagementRepositoryImpl
    implements PlatformNetworkManagementRepository {
  const PlatformNetworkManagementRepositoryImpl(this._remote);

  final PlatformNetworkManagementRemoteDataSource _remote;

  @override
  Future<PlatformNetworkDirectoryPageEntity> getTrashedNetworks({
    String? cursor,
    String? search,
    List<PlatformNetworkGridFilter> columnFilters = const [],
    List<PlatformNetworkGridSort> sorts = const [],
  }) => _remote.getTrashedNetworks(
    cursor: cursor,
    search: search,
    columnFilters: columnFilters,
    sorts: sorts,
  );

  @override
  Future<OperationResult<void>> bulkSetNetworkStatus({
    required List<int> networkIds,
    required String status,
    required String reason,
  }) => _remote.bulkSetNetworkStatus(
    networkIds: networkIds,
    status: status,
    reason: reason,
  );

  @override
  Future<OperationResult<void>> bulkDeleteNetworks(List<int> networkIds) =>
      _remote.bulkDeleteNetworks(networkIds);

  @override
  Future<OperationResult<void>> bulkRestoreNetworks(List<int> networkIds) =>
      _remote.bulkRestoreNetworks(networkIds);

  @override
  Future<PlatformNetworkMembersPageEntity> getMembers({
    required int networkId,
    String? cursor,
    String? search,
    String? status,
  }) => _remote.getMembers(
    networkId: networkId,
    cursor: cursor,
    search: search,
    status: status,
  );

  @override
  Future<List<PlatformNetworkAssignableRoleEntity>> getAssignableRoles(
    int networkId,
  ) => _remote.getAssignableRoles(networkId);

  @override
  Future<OperationResult<PlatformNetworkDirectoryEntity>> updateNetwork({
    required int networkId,
    required Map<String, dynamic> fields,
  }) => _remote.updateNetwork(networkId: networkId, fields: fields);

  @override
  Future<OperationResult<PlatformNetworkDirectoryEntity>> updateNetworkStatus({
    required int networkId,
    required String status,
    required String reason,
  }) => _remote.updateNetworkStatus(
    networkId: networkId,
    status: status,
    reason: reason,
  );

  @override
  Future<OperationResult<void>> deleteNetwork(int networkId) =>
      _remote.deleteNetwork(networkId);

  @override
  Future<OperationResult<void>> restoreNetwork(int networkId) =>
      _remote.restoreNetwork(networkId);

  @override
  Future<OperationResult<PlatformNetworkMemberEntity>> addMember({
    required int networkId,
    required String phoneNumber,
    required int roleId,
    required String status,
  }) => _remote.addMember(
    networkId: networkId,
    phoneNumber: phoneNumber,
    roleId: roleId,
    status: status,
  );

  @override
  Future<OperationResult<PlatformNetworkMemberEntity>> updateMemberRole({
    required int networkId,
    required int userId,
    required int roleId,
    required String reason,
  }) => _remote.updateMemberRole(
    networkId: networkId,
    userId: userId,
    roleId: roleId,
    reason: reason,
  );

  @override
  Future<OperationResult<PlatformNetworkMemberEntity>> updateMemberStatus({
    required int networkId,
    required int userId,
    required String status,
    required String reason,
  }) => _remote.updateMemberStatus(
    networkId: networkId,
    userId: userId,
    status: status,
    reason: reason,
  );

  @override
  Future<OperationResult<void>> removeMember({
    required int networkId,
    required int userId,
    required String reason,
  }) => _remote.removeMember(
    networkId: networkId,
    userId: userId,
    reason: reason,
  );
}
