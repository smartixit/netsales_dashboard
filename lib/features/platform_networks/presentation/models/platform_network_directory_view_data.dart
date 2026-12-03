import 'package:flutter/services.dart' show TextEditingValue;
import 'package:flutter/widgets.dart' show ScrollController, TextEditingController;
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_relationship_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_history_item_view_data.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/adapters/platform_network_directory_grid_source.dart';

enum PlatformNetworkDirectorySection { directory, details }

enum PlatformNetworkDetailTab { overview, relationships, agreements, events, members }

class PlatformNetworkDirectoryViewData {
  const PlatformNetworkDirectoryViewData({
    required this.section,
    required this.isTrashView,
    required this.canViewTrash,
    required this.canRestoreNetwork,
    required this.selectedTab,
    required this.selectedNetwork,
    required this.networkStatusPresentation,
    required this.searchInput,
    required this.searchController,
    required this.statusFilter,
    required this.statusFilterScrollController,
    required this.membersStatusScrollController,
    required this.currentPageCount,
    required this.activeOnPage,
    required this.pendingOnPage,
    required this.rejectedOnPage,
    required this.gridSource,
    required this.selectedNetworks,
    required this.isLoading,
    required this.isEmpty,
    required this.errorMessage,
    required this.nextCursor,
    required this.previousCursor,
    required this.relationships,
    required this.isLoadingRelationships,
    required this.detailErrorMessage,
    required this.relationshipsNextCursor,
    required this.selectedRelationship,
    required this.isLoadingAgreements,
    required this.canViewAgreements,
    required this.agreementsNextCursor,
    required this.agreementHistoryItems,
    required this.isLoadingEvents,
    required this.canViewEvents,
    required this.eventsNextCursor,
    required this.eventHistoryItems,
    required this.members,
    required this.assignableRoles,
    required this.isLoadingMembers,
    required this.isLoadingMemberRoles,
    required this.isProcessingManagement,
    required this.membersErrorMessage,
    required this.membersOperationMessage,
    required this.membersOperationError,
    required this.membersSearch,
    required this.membersStatusFilter,
    required this.membersNextCursor,
    required this.membersPreviousCursor,
    required this.membersTotal,
    required this.membersActive,
    required this.membersSuspended,
    required this.membersInvited,
    required this.canEditNetwork,
    required this.canChangeNetworkStatus,
    required this.canDeleteNetwork,
    required this.canViewNetworkMembers,
    required this.canAddNetworkMembers,
    required this.canChangeMemberRoles,
    required this.canChangeMemberStatus,
    required this.canRemoveNetworkMembers,
    required this.canViewMemberSecurity,
    required this.selectedHistoryTabIndex,
  });

  final PlatformNetworkDirectorySection section;
  final bool isTrashView;
  final bool canViewTrash;
  final bool canRestoreNetwork;
  final PlatformNetworkDetailTab selectedTab;
  final PlatformNetworkDirectoryEntity? selectedNetwork;
  final EnumPresentation networkStatusPresentation;
  final TextEditingValue searchInput;
  final TextEditingController searchController;
  final String? statusFilter;
  final ScrollController statusFilterScrollController;
  final ScrollController membersStatusScrollController;

  /// Counts are deliberately scoped to the loaded cursor page. The API does
  /// not expose a total-count aggregate on this endpoint.
  final int currentPageCount;
  final int activeOnPage;
  final int pendingOnPage;
  final int rejectedOnPage;

  final PlatformNetworkDirectoryGridSource gridSource;
  final List<PlatformNetworkDirectoryEntity> selectedNetworks;
  final bool isLoading;
  final bool isEmpty;
  final String? errorMessage;
  final String? nextCursor;
  final String? previousCursor;
  final List<PlatformNetworkRelationshipEntity> relationships;
  final bool isLoadingRelationships;
  final String? detailErrorMessage;
  final String? relationshipsNextCursor;
  final PlatformNetworkRelationshipEntity? selectedRelationship;
  final bool isLoadingAgreements;
  final bool canViewAgreements;
  final String? agreementsNextCursor;
  final List<PlatformNetworkHistoryItemViewData> agreementHistoryItems;
  final bool isLoadingEvents;
  final bool canViewEvents;
  final String? eventsNextCursor;
  final List<PlatformNetworkHistoryItemViewData> eventHistoryItems;
  final List<PlatformNetworkMemberEntity> members;
  final List<PlatformNetworkAssignableRoleEntity> assignableRoles;
  final bool isLoadingMembers;
  final bool isLoadingMemberRoles;
  final bool isProcessingManagement;
  final String? membersErrorMessage;
  final String? membersOperationMessage;
  final String? membersOperationError;
  final String membersSearch;
  final String? membersStatusFilter;
  final String? membersNextCursor;
  final String? membersPreviousCursor;
  final int membersTotal;
  final int membersActive;
  final int membersSuspended;
  final int membersInvited;
  final bool canEditNetwork;
  final bool canChangeNetworkStatus;
  final bool canDeleteNetwork;
  final bool canViewNetworkMembers;
  final bool canAddNetworkMembers;
  final bool canChangeMemberRoles;
  final bool canChangeMemberStatus;
  final bool canRemoveNetworkMembers;
  final bool canViewMemberSecurity;

  final int selectedHistoryTabIndex;
}
