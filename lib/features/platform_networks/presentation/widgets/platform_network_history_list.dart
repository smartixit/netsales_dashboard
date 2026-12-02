import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_history_item_view_data.dart';

class PlatformNetworkHistoryList extends StatelessWidget {
  const PlatformNetworkHistoryList({
    required this.items,
    required this.isLoading,
    required this.isPermitted,
    required this.nextCursor,
    required this.onLoadMore,
    super.key,
  });

  final List<PlatformNetworkHistoryItemViewData> items;
  final bool isLoading;
  final bool isPermitted;
  final String? nextCursor;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!isPermitted)
        const ForuiAlert(
          title: Text('غير مصرح'),
          subtitle: Text('لا تتوفر لديك صلاحية الاطلاع على هذا السجل.'),
        )
      else if (isLoading && items.isEmpty)
        const Center(child: ForuiCircularProgress())
      else if (items.isEmpty)
        const Text('لا توجد سجلات.')
      else
        ForuiItemGroup(
          children: items
              .map(
                (item) => ForuiItem(
                  title: Text(item.title),
                  subtitle: Text(item.subtitle),
                  details: Text(item.details),
                ),
              )
              .toList(growable: false),
        ),
      if (isPermitted && nextCursor != null)
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: ForuiButton(
            variant: ForuiButtonVariant.outline,
            size: .sm,
            onPress: isLoading ? null : onLoadMore,
            child: const Text('تحميل المزيد'),
          ),
        ),
    ],
  );
}
