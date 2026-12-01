import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_currency_model.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_json.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_price_entity.dart';

class PlatformBillingPriceModel extends PlatformBillingPriceEntity {
  const PlatformBillingPriceModel({
    required super.id,
    required super.currency,
    required super.unitAmount,
    required super.setupFee,
    required super.billingInterval,
    required super.billingIntervalLabel,
    required super.intervalCount,
    required super.isActive,
  });

  factory PlatformBillingPriceModel.fromJson(dynamic value) {
    final json = PlatformBillingJson.map(value);
    final currency = PlatformBillingJson.map(json['currency']);
    return PlatformBillingPriceModel(
      id: PlatformBillingJson.integer(json['price_id']),
      currency: currency.isEmpty
          ? null
          : PlatformBillingCurrencyModel.fromJson(currency),
      unitAmount: PlatformBillingJson.string(json['unit_amount']),
      setupFee: PlatformBillingJson.string(json['setup_fee']),
      billingInterval: PlatformBillingJson.string(json['billing_interval']),
      billingIntervalLabel:
          PlatformBillingJson.string(json['billing_interval_label']),
      intervalCount: PlatformBillingJson.integer(json['interval_count'], 1),
      isActive: PlatformBillingJson.boolean(json['is_active']),
    );
  }
}
