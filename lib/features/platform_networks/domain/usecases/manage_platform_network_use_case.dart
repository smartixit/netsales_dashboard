import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_page_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/repositories/platform_network_management_repository.dart';

class ManagePlatformNetworkUseCase {
  const ManagePlatformNetworkUseCase(this._repository);

  final PlatformNetworkManagementRepository _repository;

  Future<PlatformNetworkDirectoryPageEntity> getTrashedNetworks({
    String? cursor,
    String? search,
    List<PlatformNetworkGridFilter> columnFilters = const [],
    List<PlatformNetworkGridSort> sorts = const [],
  }) => _repository.getTrashedNetworks(
    cursor: cursor,
    search: search,
    columnFilters: columnFilters,
    sorts: sorts,
  );

  Future<OperationResult<void>> bulkSetNetworkStatus({
    required List<int> networkIds,
    required String status,
    required String reason,
  }) => _repository.bulkSetNetworkStatus(
    networkIds: networkIds,
    status: status,
    reason: reason,
  );

  Future<OperationResult<void>> bulkDeleteNetworks(List<int> networkIds) =>
      _repository.bulkDeleteNetworks(networkIds);

  Future<OperationResult<void>> bulkRestoreNetworks(List<int> networkIds) =>
      _repository.bulkRestoreNetworks(networkIds);

  Future<PlatformNetworkMembersPageEntity> getMembers({
    required int networkId,
    String? cursor,
    String? search,
    String? status,
  }) => _repository.getMembers(
    networkId: networkId,
    cursor: cursor,
    search: search,
    status: status,
  );

  Future<List<PlatformNetworkAssignableRoleEntity>> getAssignableRoles(
    int networkId,
  ) => _repository.getAssignableRoles(networkId);

  Future<OperationResult<PlatformNetworkDirectoryEntity>> updateNetwork({
    required int networkId,
    required Map<String, dynamic> fields,
  }) => _repository.updateNetwork(networkId: networkId, fields: fields);

  Future<OperationResult<PlatformNetworkDirectoryEntity>> updateNetworkStatus({
    required int networkId,
    required String status,
    required String reason,
  }) => _repository.updateNetworkStatus(
    networkId: networkId,
    status: status,
    reason: reason,
  );

  Future<OperationResult<void>> deleteNetwork(int networkId) =>
      _repository.deleteNetwork(networkId);

  Future<OperationResult<void>> restoreNetwork(int networkId) =>
      _repository.restoreNetwork(networkId);

  Future<OperationResult<PlatformNetworkMemberEntity>> addMember({
    required int networkId,
    required String phoneNumber,
    required int roleId,
    required String status,
  }) => _repository.addMember(
    networkId: networkId,
    phoneNumber: phoneNumber,
    roleId: roleId,
    status: status,
  );

  Future<OperationResult<PlatformNetworkMemberEntity>> updateMemberRole({
    required int networkId,
    required int userId,
    required int roleId,
    required String reason,
  }) => _repository.updateMemberRole(
    networkId: networkId,
    userId: userId,
    roleId: roleId,
    reason: reason,
  );

  Future<OperationResult<PlatformNetworkMemberEntity>> updateMemberStatus({
    required int networkId,
    required int userId,
    required String status,
    required String reason,
  }) => _repository.updateMemberStatus(
    networkId: networkId,
    userId: userId,
    status: status,
    reason: reason,
  );

  Future<OperationResult<void>> removeMember({
    required int networkId,
    required int userId,
    required String reason,
  }) => _repository.removeMember(
    networkId: networkId,
    userId: userId,
    reason: reason,
  );
}
