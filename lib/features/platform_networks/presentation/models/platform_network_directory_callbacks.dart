import 'package:flutter/widgets.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_entity.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_view_data.dart' show PlatformNetworkDetailTab;
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_relationship_entity.dart';

class PlatformNetworkDirectoryCallbacks {
  const PlatformNetworkDirectoryCallbacks({
    required this.onSearchChanged,
    required this.onStatusChanged,
    required this.onSortRequested,
    required this.onFilterRequested,
    required this.onSelectionChanged,
    required this.onClearSelection,
    required this.onBulkStatusRequested,
    required this.onBulkDeleteRequested,
    required this.onBulkRestoreRequested,
    required this.onClearFilters,
    required this.onRefresh,
    required this.onRetry,
    required this.onPreviousPage,
    required this.onNextPage,
    required this.onColumnVisibilityChanged,
    required this.onColumnsReordered,
    required this.onNetworkCellTap,
    required this.onOpenNetwork,
    required this.onBack,
    required this.onOpenTrash,
    required this.onExitTrash,
    required this.onRestoreNetwork,
    required this.onDetailTabChanged,
    required this.onRetryRelationships,
    required this.onRetryAgreements,
    required this.onRetryEvents,
    required this.onSelectRelationship,
    required this.onLoadMoreRelationships,
    required this.onHistoryTabChanged,
    required this.onLoadMoreAgreements,
    required this.onLoadMoreEvents,
    required this.onNetworkStatusRequested,
    required this.onNetworkEditRequested,
    required this.onNetworkDeleteRequested,
    required this.onMembersSearchChanged,
    required this.onMembersStatusChanged,
    required this.onMembersRefresh,
    required this.onMembersRetry,
    required this.onMembersNextPage,
    required this.onMembersPreviousPage,
    required this.onAddMember,
    required this.onChangeMemberRole,
    required this.onChangeMemberStatus,
    required this.onRemoveMember,
  });

  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String?> onStatusChanged;
  final void Function(
    SortColumnDetails? next,
    SortColumnDetails? previous,
  ) onSortRequested;
  final ValueChanged<DataGridFilterChangeDetails> onFilterRequested;
  final void Function(
    List<PlatformNetworkDirectoryEntity> selected,
    List<PlatformNetworkDirectoryEntity> deselected,
  ) onSelectionChanged;
  final VoidCallback onClearSelection;
  final void Function(NetworkStatus status, String reason)
      onBulkStatusRequested;
  final VoidCallback onBulkDeleteRequested;
  final VoidCallback onBulkRestoreRequested;
  final VoidCallback onClearFilters;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final Future<void> Function() onPreviousPage;
  final Future<void> Function() onNextPage;
  final ValueChanged<String> onColumnVisibilityChanged;
  final VoidCallback onColumnsReordered;
  final DataGridCellTapCallback onNetworkCellTap;
  final ValueChanged<PlatformNetworkDirectoryEntity> onOpenNetwork;
  final VoidCallback onBack;
  final VoidCallback onOpenTrash;
  final VoidCallback onExitTrash;
  final ValueChanged<PlatformNetworkDirectoryEntity> onRestoreNetwork;
  final ValueChanged<PlatformNetworkDetailTab> onDetailTabChanged;
  final VoidCallback onRetryRelationships;
  final VoidCallback onRetryAgreements;
  final VoidCallback onRetryEvents;
  final ValueChanged<PlatformNetworkRelationshipEntity> onSelectRelationship;
  final VoidCallback onLoadMoreRelationships;
  final ValueChanged<int> onHistoryTabChanged;
  final VoidCallback onLoadMoreAgreements;
  final VoidCallback onLoadMoreEvents;
  final void Function(
    PlatformNetworkDirectoryEntity network,
    NetworkStatus status,
    String reason,
  ) onNetworkStatusRequested;
  final void Function(
    PlatformNetworkDirectoryEntity network,
    Map<String, dynamic> fields,
  ) onNetworkEditRequested;
  final ValueChanged<PlatformNetworkDirectoryEntity> onNetworkDeleteRequested;
  final ValueChanged<String> onMembersSearchChanged;
  final ValueChanged<String?> onMembersStatusChanged;
  final Future<void> Function() onMembersRefresh;
  final VoidCallback onMembersRetry;
  final Future<void> Function() onMembersNextPage;
  final Future<void> Function() onMembersPreviousPage;
  final void Function(String phoneNumber, int roleId, String status) onAddMember;
  final void Function(
    PlatformNetworkMemberEntity member,
    int roleId,
    String reason,
  ) onChangeMemberRole;
  final void Function(
    PlatformNetworkMemberEntity member,
    String status,
    String reason,
  ) onChangeMemberStatus;
  final void Function(PlatformNetworkMemberEntity member, String reason)
      onRemoveMember;
}
