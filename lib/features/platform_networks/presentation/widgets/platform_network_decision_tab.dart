import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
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
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (network.status == NetworkStatus.pending)
          const ForuiAlert(
            title: Text('ما الذي ستفعله الموافقة؟'),
            subtitle: Text(
              'ستحوّل الشبكة إلى نشطة، وتفعّل حساب مالكها وأجهزته، وتجهّز محفظة الشبكة وإعدادات الرسائل الأساسية. لن تنشئ الموافقة اشتراكًا أو تبدأ تجربة تلقائيًا.',
            ),
          ),
        ForuiItemGroup(
          children: [
        ForuiItem(
          title: const Text('حالة الطلب'),
          subtitle: Text(network.statusLabel),
        ),
        ForuiItem(
          title: const Text('تاريخ الاعتماد'),
          subtitle: Text(network.approvedAt ?? 'لم يتم الاعتماد'),
        ),
        ForuiItem(
          title: const Text('تاريخ الرفض'),
          subtitle: Text(network.rejectedAt ?? 'لم يتم الرفض'),
        ),
        if (network.rejectionReason != null)
          ForuiItem(
            title: const Text('سبب الرفض المسجل'),
            subtitle: Text(network.rejectionReason!),
          ),
          ],
        ),
      ],
    ),
  );
}
