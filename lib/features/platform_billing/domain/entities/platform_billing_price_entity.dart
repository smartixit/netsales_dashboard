import 'package:netsales_dashboard/core/enums/billing_interval.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_currency_entity.dart';

class PlatformBillingPriceEntity {
  const PlatformBillingPriceEntity({
    required this.id,
    required this.currency,
    required this.unitAmount,
    required this.setupFee,
    required this.billingInterval,
    required this.billingIntervalLabel,
    required this.intervalCount,
    required this.isActive,
  });

  final int id;
  final PlatformBillingCurrencyEntity? currency;
  final String unitAmount;
  final String setupFee;
  final BillingInterval billingInterval;
  final String billingIntervalLabel;
  final int intervalCount;
  final bool isActive;
}
