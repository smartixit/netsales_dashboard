import 'package:netsales_dashboard/core/enums/billing_interval.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_currency_model.dart';
import 'package:netsales_dashboard/core/utils/json_parser.dart';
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
    final json = JsonParser.map(value);
    final currency = JsonParser.map(json['currency']);
    return PlatformBillingPriceModel(
      id: JsonParser.intValue(json['price_id']),
      currency: currency.isEmpty
          ? null
          : PlatformBillingCurrencyModel.fromJson(currency),
      unitAmount: JsonParser.string(json['unit_amount']),
      setupFee: JsonParser.string(json['setup_fee']),
      billingInterval: BillingInterval.fromWire(
        JsonParser.nullableString(json['billing_interval']),
      ),
      billingIntervalLabel:
          JsonParser.string(json['billing_interval_label']),
      intervalCount: JsonParser.intValue(json['interval_count'], 1),
      isActive: JsonParser.boolean(json['is_active']),
    );
  }
}
