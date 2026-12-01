import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_json.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_currency_entity.dart';

class PlatformBillingCurrencyModel extends PlatformBillingCurrencyEntity {
  const PlatformBillingCurrencyModel({
    required super.id,
    required super.code,
    required super.name,
    required super.nativeName,
    required super.symbol,
    required super.decimalPlaces,
    required super.isActive,
  });

  factory PlatformBillingCurrencyModel.fromJson(dynamic value) {
    final json = PlatformBillingJson.map(value);
    return PlatformBillingCurrencyModel(
      id: PlatformBillingJson.integer(json['currency_id']),
      code: PlatformBillingJson.string(json['code']),
      name: PlatformBillingJson.string(json['name']),
      nativeName: PlatformBillingJson.nullableString(json['native_name']),
      symbol: PlatformBillingJson.string(json['symbol']),
      decimalPlaces: PlatformBillingJson.integer(json['decimal_places'], 2),
      isActive: PlatformBillingJson.boolean(json['is_active']),
    );
  }
}
