import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';

class PlatformNetworkDecisionTab extends StatelessWidget {
  const PlatformNetworkDecisionTab({
    required this.network,
    super.key,
  });

  final PlatformNetworkReviewEntity network;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsetsDirectional.only(top: 14, bottom: 12),
    child: FItemGroup(
      children: [
        FItem(
          title: const Text('حالة الطلب'),
          subtitle: Text(network.statusLabel),
        ),
        FItem(
          title: const Text('تاريخ الاعتماد'),
          subtitle: Text(network.approvedAt ?? 'لم يتم الاعتماد'),
        ),
        FItem(
          title: const Text('تاريخ الرفض'),
          subtitle: Text(network.rejectedAt ?? 'لم يتم الرفض'),
        ),
        if (network.rejectionReason != null)
          FItem(
            title: const Text('سبب الرفض المسجل'),
            subtitle: Text(network.rejectionReason!),
          ),
      ],
    ),
  );
}
