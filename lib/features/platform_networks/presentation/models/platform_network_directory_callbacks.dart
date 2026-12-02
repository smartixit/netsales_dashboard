import 'package:flutter/services.dart' show TextEditingValue;
import 'package:flutter/widgets.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_relationship_entity.dart';

class PlatformNetworkDirectoryCallbacks {
  const PlatformNetworkDirectoryCallbacks({
    required this.onSearchChanged,
    required this.onRetry,
    required this.onPreviousPage,
    required this.onNextPage,
    required this.onNetworkCellTap,
    required this.onBack,
    required this.onSelectRelationship,
    required this.onLoadMoreRelationships,
    required this.onHistoryTabChanged,
    required this.onLoadMoreAgreements,
    required this.onLoadMoreEvents,
  });

  final ValueChanged<TextEditingValue> onSearchChanged;
  final VoidCallback onRetry;
  final VoidCallback onPreviousPage;
  final VoidCallback onNextPage;
  final DataGridCellTapCallback onNetworkCellTap;
  final VoidCallback onBack;
  final ValueChanged<PlatformNetworkRelationshipEntity> onSelectRelationship;
  final VoidCallback onLoadMoreRelationships;
  final ValueChanged<int> onHistoryTabChanged;
  final VoidCallback onLoadMoreAgreements;
  final VoidCallback onLoadMoreEvents;
}
