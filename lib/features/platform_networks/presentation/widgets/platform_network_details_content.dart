import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_callbacks.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_view_data.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_relationship_history.dart';

class PlatformNetworkDetailsContent extends StatelessWidget {
  const PlatformNetworkDetailsContent({
    required this.data,
    required this.callbacks,
    required this.network,
    super.key,
  });

  final PlatformNetworkDirectoryViewData data;
  final PlatformNetworkDirectoryCallbacks callbacks;
  final PlatformNetworkDirectoryEntity network;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          ForuiButton(
            variant: ForuiButtonVariant.ghost,
            onPress: callbacks.onBack,
            child: const Text('العودة إلى الشبكات'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              network.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      ForuiCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ForuiItemGroup(
            children: [
              ForuiItem(
                title: const Text('المعرف'),
                subtitle: Text(network.networkUuid),
              ),
              ForuiItem(
                title: const Text('المالك'),
                subtitle: Text(network.holderName ?? '—'),
              ),
              ForuiItem(
                title: const Text('الهاتف'),
                subtitle: Text(network.phoneNumber ?? '—'),
              ),
              ForuiItem(
                title: const Text('البريد'),
                subtitle: Text(network.email ?? '—'),
              ),
              ForuiItem(
                title: const Text('الموقع'),
                subtitle: Text(
                  network.locationLabel.isEmpty
                      ? '—'
                      : network.locationLabel,
                ),
              ),
              ForuiItem(
                title: const Text('الحالة'),
                subtitle: CustomStatusBadge.fromPresentation(
                  data.networkStatusPresentation,
                  isCompact: true,
                ),
              ),
              ForuiItem(
                title: const Text('تاريخ الإنشاء'),
                subtitle: Text(network.createdAt ?? '—'),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      ForuiCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'علاقات الشبكة',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (data.isLoadingRelationships && data.relationships.isEmpty)
                const Center(child: ForuiCircularProgress()),
              if (data.detailErrorMessage != null)
                ForuiAlert(
                  variant: ForuiAlertVariant.destructive,
                  title: const Text('تعذر تحميل التفاصيل'),
                  subtitle: Text(data.detailErrorMessage!),
                ),
              if (!data.isLoadingRelationships &&
                  data.relationships.isEmpty &&
                  data.detailErrorMessage == null)
                const Text('لا توجد نقاط بيع مرتبطة بهذه الشبكة.'),
              if (data.relationships.isNotEmpty)
                ForuiItemGroup(
                  children: data.relationships
                      .map(
                        (relationship) => ForuiItem(
                          title: Text(relationship.posName),
                          subtitle: Text(
                            relationship.locationLabel.isEmpty
                                ? relationship.posUuid
                                : relationship.locationLabel,
                          ),
                          details: Text(relationship.statusLabel),
                          selected:
                              data.selectedRelationship?.id == relationship.id,
                          onPress: () =>
                              callbacks.onSelectRelationship(relationship),
                        ),
                      )
                      .toList(growable: false),
                ),
              if (data.relationshipsNextCursor != null)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: ForuiButton(
                    variant: ForuiButtonVariant.outline,
                    size: .sm,
                    onPress: data.isLoadingRelationships
                        ? null
                        : callbacks.onLoadMoreRelationships,
                    child: const Text('تحميل المزيد'),
                  ),
                ),
            ],
          ),
        ),
      ),
      if (data.selectedRelationship != null) ...[
        const SizedBox(height: 16),
        PlatformNetworkRelationshipHistory(
          data: data,
          callbacks: callbacks,
          relationshipName: data.selectedRelationship!.posName,
        ),
      ],
    ],
  );
}
