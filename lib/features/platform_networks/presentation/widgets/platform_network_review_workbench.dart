import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';
import 'package:netsales_dashboard/widgets/data_grid/adapters/net_sales_data_grid_source.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_detail_pane.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_queue_pane.dart';

class PlatformNetworkReviewWorkbench extends StatelessWidget {
  const PlatformNetworkReviewWorkbench({
    required this.source,
    required this.networks,
    required this.selectedNetwork,
    required this.searchQuery,
    required this.searchController,
    required this.onSearchChanged,
    required this.onToggleColumnVisibility,
    required this.onColumnsReordered,
    required this.onSortRequested,
    required this.onFilterRequested,
    required this.isQueueLoading,
    required this.isDetailLoading,
    required this.isProcessing,
    required this.canApprove,
    required this.canReject,
    required this.canViewBilling,
    required this.commercialController,
    required this.onCreateSubscriptionRequested,
    required this.onApproveTrialRequested,
    required this.queueError,
    required this.operationError,
    required this.operationMessage,
    required this.nextCursor,
    required this.previousCursor,
    required this.onRefresh,
    required this.onNextPage,
    required this.onPreviousPage,
    required this.onSelectNetwork,
    required this.onApprove,
    required this.onReject,
    super.key,
  });

  final NetSalesDataGridSource<PlatformNetworkReviewEntity> source;
  final List<PlatformNetworkReviewEntity> networks;
  final PlatformNetworkReviewEntity? selectedNetwork;
  final String searchQuery;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onToggleColumnVisibility;
  final VoidCallback onColumnsReordered;
  final void Function(
    SortColumnDetails? next,
    SortColumnDetails? previous,
  ) onSortRequested;
  final ValueChanged<DataGridFilterChangeDetails> onFilterRequested;
  final bool isQueueLoading;
  final bool isDetailLoading;
  final bool isProcessing;
  final bool canApprove;
  final bool canReject;
  final bool canViewBilling;
  final PlatformNetworkCommercialController commercialController;
  final VoidCallback onCreateSubscriptionRequested;
  final ValueChanged<int> onApproveTrialRequested;
  final String? queueError;
  final String? operationError;
  final String? operationMessage;
  final String? nextCursor;
  final String? previousCursor;
  final VoidCallback onRefresh;
  final Future<void> Function() onNextPage;
  final Future<void> Function() onPreviousPage;
  final ValueChanged<int> onSelectNetwork;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final queue = PlatformNetworkQueuePane(
      source: source,
      networks: networks,
      selectedNetworkId: selectedNetwork?.id,
      searchQuery: searchQuery,
      searchController: searchController,
      onSearchChanged: onSearchChanged,
      onToggleColumnVisibility: onToggleColumnVisibility,
      onColumnsReordered: onColumnsReordered,
      onSortRequested: onSortRequested,
      onFilterRequested: onFilterRequested,
      isLoading: isQueueLoading,
      errorMessage: queueError,
      nextCursor: nextCursor,
      previousCursor: previousCursor,
      onSelectNetwork: onSelectNetwork,
      onRefresh: onRefresh,
      onNextPage: onNextPage,
      onPreviousPage: onPreviousPage,
    );
    final detail = PlatformNetworkDetailPane(
      network: selectedNetwork,
      isLoading: isDetailLoading,
      isProcessing: isProcessing || isDetailLoading,
      canApprove: canApprove,
      canReject: canReject,
      canViewBilling: canViewBilling,
      commercialController: commercialController,
      onCreateSubscriptionRequested: onCreateSubscriptionRequested,
      onApproveTrialRequested: onApproveTrialRequested,
      errorMessage: operationError,
      operationMessage: operationMessage,
      onApprove: onApprove,
      onReject: onReject,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1040;
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.xs,
              end: AppSpacing.xs,
              top: AppSpacing.xs,
              bottom: AppSpacing.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (wide)
                  SizedBox(
                    height: 710,
                    child: ForuiResizable(
                      axis: Axis.horizontal,
                      crossAxisExtent: 710,
                      children: [
                        ForuiResizableRegion.flex(
                          flex: 7,
                          minFlex: 5,
                          builder: (_, _, _) => detail,
                        ),
                        ForuiResizableRegion.flex(
                          flex: 4,
                          minFlex: 3,
                          builder: (_, _, _) => queue,
                        ),
                      ],
                    ),
                  )
                else ...[
                  SizedBox(height: 440, child: queue),
                  SizedBox(height: AppSpacing.lg),
                  SizedBox(height: 720, child: detail),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

