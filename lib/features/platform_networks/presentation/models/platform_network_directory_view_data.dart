import 'package:flutter/services.dart' show TextEditingValue;
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_relationship_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_history_item_view_data.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/adapters/platform_network_directory_grid_source.dart';

enum PlatformNetworkDirectorySection { directory, details }

enum PlatformNetworkDetailTab { overview, relationships, agreements, events }

class PlatformNetworkDirectoryViewData {
  const PlatformNetworkDirectoryViewData({
    required this.section,
    required this.selectedNetwork,
    required this.networkStatusPresentation,
    required this.searchInput,
    required this.statusFilter,
    required this.currentPageCount,
    required this.activeOnPage,
    required this.pendingOnPage,
    required this.rejectedOnPage,
    required this.gridSource,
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
    required this.selectedHistoryTabIndex,
  });

  final PlatformNetworkDirectorySection section;
  final PlatformNetworkDirectoryEntity? selectedNetwork;
  final EnumPresentation networkStatusPresentation;
  final TextEditingValue searchInput;
  final String? statusFilter;

  /// Counts are deliberately scoped to the loaded cursor page. The API does
  /// not expose a total-count aggregate on this endpoint.
  final int currentPageCount;
  final int activeOnPage;
  final int pendingOnPage;
  final int rejectedOnPage;

  final PlatformNetworkDirectoryGridSource gridSource;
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
  final int selectedHistoryTabIndex;
}
