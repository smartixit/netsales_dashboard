import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';

class PlatformNetworkCommercialTab extends StatelessWidget {
  const PlatformNetworkCommercialTab({
    required this.network,
    super.key,
  });

  final PlatformNetworkReviewEntity network;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(top: 14),
    child: FAlert(
      title: const Text('الإعداد التجاري مستقل عن اعتماد الشبكة'),
      subtitle: Text(
        network.status == 'ACTIVE'
            ? 'اعتماد الشبكة لم يبدأ اشتراكًا أو تجربة. ستظهر هنا بيانات حساب الفوترة والخطة والاستحقاقات بعد تحميل عقود Billing المرتبطة بهذه الشبكة.'
            : 'لن يتم إعداد اشتراك أو تجربة قبل اعتماد الشبكة. تبقى هذه الخطوة منفصلة عن قرار المراجعة.',
      ),
      icon: const Icon(FIcons.walletCards),
    ),
  );
}
