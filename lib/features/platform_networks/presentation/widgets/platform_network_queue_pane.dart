import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';

class PlatformNetworkQueuePane extends StatelessWidget {
  const PlatformNetworkQueuePane({
    required this.networks,
    required this.selectedNetworkId,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.isLoading,
    required this.errorMessage,
    required this.nextCursor,
    required this.previousCursor,
    required this.onSelectNetwork,
    required this.onRefresh,
    required this.onNextPage,
    required this.onPreviousPage,
    super.key,
  });

  final List<PlatformNetworkReviewEntity> networks;
  final int? selectedNetworkId;
  final String searchQuery;
  final ValueChanged<TextEditingValue> onSearchChanged;
  final bool isLoading;
  final String? errorMessage;
  final String? nextCursor;
  final String? previousCursor;
  final ValueChanged<int> onSelectNetwork;
  final VoidCallback onRefresh;
  final VoidCallback onNextPage;
  final VoidCallback onPreviousPage;

  @override
  Widget build(BuildContext context) => ForuiCard(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'طلبات بانتظار المراجعة',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              ForuiButton(
                variant: FButtonVariant.ghost,
                onPress: isLoading ? null : onRefresh,
                child: const Text('تحديث'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'تُعرض الطلبات حسب ترتيب وصولها من الخادم.',
            style: context.theme.typography.body.xs.copyWith(
              color: context.theme.colors.mutedForeground,
            ),
          ),
          const SizedBox(height: 12),
          ForuiTextFormField(
            control: ForuiTextFieldControl.lifted(
              value: TextEditingValue(text: searchQuery),
              onChange: onSearchChanged,
            ),
            label: const Text('البحث في الطلبات'),
            hint: 'اسم الشبكة أو بيانات الاتصال',
          ),
          const SizedBox(height: 12),
          if (errorMessage != null)
            ForuiAlert(
              variant: FAlertVariant.destructive,
              title: const Text('تعذر تحميل قائمة الطلبات'),
              subtitle: Text(errorMessage!),
            ),
          if (isLoading && networks.isEmpty)
            const Expanded(child: Center(child: ForuiCircularProgress())),
          if (!isLoading && networks.isEmpty && errorMessage == null)
            const Expanded(
              child: Center(
                child: ForuiAlert(
                  title: Text('لا توجد طلبات معلقة'),
                  subtitle: Text('ستظهر طلبات الشبكات الجديدة هنا عند وصولها.'),
                ),
              ),
            ),
          if (networks.isNotEmpty)
            Expanded(
              child: SingleChildScrollView(
                child: ForuiItemGroup(
                  children: networks
                      .map(
                        (network) => ForuiItem(
                          title: Text(network.name),
                          subtitle: Text(
                            network.holderName ?? 'بيانات المالك غير متاحة',
                          ),
                          details: Text(network.createdAt ?? '—'),
                          selected: network.id == selectedNetworkId,
                          onPress: () => onSelectNetwork(network.id),
                        ),
                      )
                      .toList(growable: false),
                ),
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              ForuiButton(
                variant: FButtonVariant.outline,
                size: FButtonSize.sm,
                onPress: previousCursor == null || isLoading
                    ? null
                    : onPreviousPage,
                child: const Text('السابق'),
              ),
              const Spacer(),
              ForuiButton(
                variant: FButtonVariant.outline,
                size: FButtonSize.sm,
                onPress: nextCursor == null || isLoading ? null : onNextPage,
                child: const Text('التالي'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
