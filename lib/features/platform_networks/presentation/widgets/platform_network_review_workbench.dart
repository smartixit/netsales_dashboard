import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_detail_pane.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_queue_pane.dart';

class PlatformNetworkReviewWorkbench extends StatelessWidget {
  const PlatformNetworkReviewWorkbench({
    required this.networks,
    required this.selectedNetwork,
    required this.searchQuery,
    required this.onSearchChanged,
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
    required this.onClose,
    required this.onRefresh,
    required this.onNextPage,
    required this.onPreviousPage,
    required this.onSelectNetwork,
    required this.onApprove,
    required this.onReject,
    super.key,
  });

  final List<PlatformNetworkReviewEntity> networks;
  final PlatformNetworkReviewEntity? selectedNetwork;
  final String searchQuery;
  final ValueChanged<TextEditingValue> onSearchChanged;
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
  final VoidCallback onClose;
  final VoidCallback onRefresh;
  final VoidCallback onNextPage;
  final VoidCallback onPreviousPage;
  final ValueChanged<int> onSelectNetwork;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مركز مراجعة الشبكات',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 4),
                Text('راجع الطلب واتخذ القرار مع إبقاء قائمة الانتظار في السياق نفسه.'),
              ],
            ),
          ),
          ForuiButton(
            variant: ForuiButtonVariant.ghost,
            onPress: onClose,
            child: const Text('العودة إلى مركز العمل'),
          ),
        ],
      ),
      const SizedBox(height: 14),
      SizedBox(
        height: 680,
        child: ForuiResizable(
          axis: Axis.horizontal,
          crossAxisExtent: 680,
          children: [
            ForuiResizableRegion.flex(
              flex: 7,
              minFlex: 5,
              builder: (_, _, _) => PlatformNetworkDetailPane(
                network: selectedNetwork,
                isLoading: isDetailLoading,
                isProcessing: isProcessing,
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
              ),
            ),
            ForuiResizableRegion.flex(
              flex: 4,
              minFlex: 3,
              builder: (_, _, _) => PlatformNetworkQueuePane(
                networks: networks,
                selectedNetworkId: selectedNetwork?.id,
                searchQuery: searchQuery,
                onSearchChanged: onSearchChanged,
                isLoading: isQueueLoading,
                errorMessage: queueError,
                nextCursor: nextCursor,
                previousCursor: previousCursor,
                onSelectNetwork: onSelectNetwork,
                onRefresh: onRefresh,
                onNextPage: onNextPage,
                onPreviousPage: onPreviousPage,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
