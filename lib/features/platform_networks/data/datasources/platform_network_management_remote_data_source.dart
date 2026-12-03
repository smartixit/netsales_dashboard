import 'package:netsales_dashboard/core/entities/operation_result.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_page_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';

abstract interface class PlatformNetworkManagementRemoteDataSource {
  Future<PlatformNetworkDirectoryPageEntity> getTrashedNetworks({
    String? cursor,
    String? search,
    List<PlatformNetworkGridFilter> columnFilters = const [],
    List<PlatformNetworkGridSort> sorts = const [],
  });

  Future<OperationResult<void>> bulkSetNetworkStatus({
    required List<int> networkIds,
    required String status,
    required String reason,
  });
  Future<OperationResult<void>> bulkDeleteNetworks(List<int> networkIds);
  Future<OperationResult<void>> bulkRestoreNetworks(List<int> networkIds);

  Future<PlatformNetworkMembersPageEntity> getMembers({
    required int networkId,
    String? cursor,
    String? search,
    String? status,
  });

  Future<List<PlatformNetworkAssignableRoleEntity>> getAssignableRoles(
    int networkId,
  );

  Future<OperationResult<PlatformNetworkDirectoryEntity>> updateNetwork({
    required int networkId,
    required Map<String, dynamic> fields,
  });

  Future<OperationResult<PlatformNetworkDirectoryEntity>> updateNetworkStatus({
    required int networkId,
    required String status,
    required String reason,
  });

  Future<OperationResult<void>> deleteNetwork(int networkId);
  Future<OperationResult<void>> restoreNetwork(int networkId);

  Future<OperationResult<PlatformNetworkMemberEntity>> addMember({
    required int networkId,
    required String phoneNumber,
    required int roleId,
    required String status,
  });

  Future<OperationResult<PlatformNetworkMemberEntity>> updateMemberRole({
    required int networkId,
    required int userId,
    required int roleId,
    required String reason,
  });

  Future<OperationResult<PlatformNetworkMemberEntity>> updateMemberStatus({
    required int networkId,
    required int userId,
    required String status,
    required String reason,
  });

  Future<OperationResult<void>> removeMember({
    required int networkId,
    required int userId,
    required String reason,
  });
}
