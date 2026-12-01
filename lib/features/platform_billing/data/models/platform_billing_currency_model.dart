import 'package:netsales_dashboard/core/utils/json_parser.dart';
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
    final json = JsonParser.map(value);
    return PlatformBillingCurrencyModel(
      id: JsonParser.intValue(json['currency_id']),
      code: JsonParser.string(json['code']),
      name: JsonParser.string(json['name']),
      nativeName: JsonParser.nullableString(json['native_name']),
      symbol: JsonParser.string(json['symbol']),
      decimalPlaces: JsonParser.intValue(json['decimal_places'], 2),
      isActive: JsonParser.boolean(json['is_active']),
    );
  }
}
