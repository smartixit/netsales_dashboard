import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_callbacks.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_view_data.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_history_list.dart';

class PlatformNetworkRelationshipHistory extends StatelessWidget {
  const PlatformNetworkRelationshipHistory({
    required this.data,
    required this.callbacks,
    required this.relationshipName,
    super.key,
  });

  final PlatformNetworkDirectoryViewData data;
  final PlatformNetworkDirectoryCallbacks callbacks;
  final String relationshipName;

  @override
  Widget build(BuildContext context) => ForuiCard(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'العلاقة مع $relationshipName',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ForuiTabs(
            key: ValueKey(data.selectedHistoryTabIndex),
            control: ForuiTabControl.managed(
              initial: data.selectedHistoryTabIndex,
              onChange: callbacks.onHistoryTabChanged,
            ),
            children: [
              ForuiTabEntry(
                label: const Text('الاتفاقيات'),
                child: PlatformNetworkHistoryList(
                  items: data.agreementHistoryItems,
                  isLoading: data.isLoadingAgreements,
                  isPermitted: data.canViewAgreements,
                  nextCursor: data.agreementsNextCursor,
                  onLoadMore: callbacks.onLoadMoreAgreements,
                ),
              ),
              ForuiTabEntry(
                label: const Text('الأحداث'),
                child: PlatformNetworkHistoryList(
                  items: data.eventHistoryItems,
                  isLoading: data.isLoadingEvents,
                  isPermitted: data.canViewEvents,
                  nextCursor: data.eventsNextCursor,
                  onLoadMore: callbacks.onLoadMoreEvents,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
