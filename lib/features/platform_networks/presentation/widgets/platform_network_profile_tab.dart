import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';

class PlatformNetworkProfileTab extends StatelessWidget {
  const PlatformNetworkProfileTab({
    required this.network,
    super.key,
  });

  final PlatformNetworkReviewEntity network;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsetsDirectional.only(top: 14, bottom: 12),
    child: ForuiItemGroup(
      children: [
        ForuiItem(
          title: const Text('المعرف الرسمي للشبكة'),
          subtitle: Text(network.networkUuid.isEmpty ? 'غير متاح' : network.networkUuid),
        ),
        ForuiItem(
          title: const Text('اسم الشبكة'),
          subtitle: Text(network.name),
        ),
        ForuiItem(
          title: const Text('مالك الشبكة'),
          subtitle: Text(network.holderName ?? 'غير متاح'),
        ),
        ForuiItem(
          title: const Text('رقم هاتف الشبكة'),
          subtitle: Text(network.phoneNumber ?? 'غير متاح'),
        ),
        ForuiItem(
          title: const Text('البريد الإلكتروني'),
          subtitle: Text(network.email ?? 'غير متاح'),
        ),
        ForuiItem(
          title: const Text('الموقع الجغرافي'),
          subtitle: Text(
            network.locationLabel.isEmpty ? 'غير متاح' : network.locationLabel,
          ),
        ),
        ForuiItem(
          title: const Text('تاريخ تقديم الطلب'),
          subtitle: Text(network.createdAt ?? 'غير متاح'),
        ),
      ],
    ),
  );
}
