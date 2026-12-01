import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_invoice_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_entity.dart';

class PlatformSubscriptionPurchaseResultEntity {
  const PlatformSubscriptionPurchaseResultEntity({
    required this.subscription,
    required this.invoice,
  });

  final PlatformSubscriptionEntity subscription;
  final PlatformInvoiceEntity? invoice;
}
