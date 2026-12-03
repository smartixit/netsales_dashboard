import 'package:flutter/widgets.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_relationship_entity.dart';

class PlatformNetworkDirectoryCallbacks {
  const PlatformNetworkDirectoryCallbacks({
    required this.onSearchChanged,
    required this.onStatusChanged,
    required this.onClearFilters,
    required this.onRefresh,
    required this.onRetry,
    required this.onPreviousPage,
    required this.onNextPage,
    required this.onNetworkCellTap,
    required this.onOpenNetwork,
    required this.onBack,
    required this.onRetryRelationships,
    required this.onRetryAgreements,
    required this.onRetryEvents,
    required this.onSelectRelationship,
    required this.onLoadMoreRelationships,
    required this.onHistoryTabChanged,
    required this.onLoadMoreAgreements,
    required this.onLoadMoreEvents,
  });

  final ValueChanged<TextEditingValue> onSearchChanged;
  final ValueChanged<String?> onStatusChanged;
  final VoidCallback onClearFilters;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final Future<void> Function() onPreviousPage;
  final Future<void> Function() onNextPage;
  final DataGridCellTapCallback onNetworkCellTap;
  final ValueChanged<PlatformNetworkDirectoryEntity> onOpenNetwork;
  final VoidCallback onBack;
  final VoidCallback onRetryRelationships;
  final VoidCallback onRetryAgreements;
  final VoidCallback onRetryEvents;
  final ValueChanged<PlatformNetworkRelationshipEntity> onSelectRelationship;
  final VoidCallback onLoadMoreRelationships;
  final ValueChanged<int> onHistoryTabChanged;
  final VoidCallback onLoadMoreAgreements;
  final VoidCallback onLoadMoreEvents;
}
