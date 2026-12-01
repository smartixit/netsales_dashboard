import 'package:netsales_dashboard/core/enums/billing_status.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_currency_model.dart';
import 'package:netsales_dashboard/core/utils/json_parser.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_account_entity.dart';

class PlatformBillingAccountModel extends PlatformBillingAccountEntity {
  const PlatformBillingAccountModel({
    required super.id,
    required super.accountNumber,
    required super.networkId,
    required super.networkName,
    required super.legalName,
    required super.billingEmail,
    required super.status,
    required super.currency,
  });

  factory PlatformBillingAccountModel.fromJson(dynamic value) {
    final json = JsonParser.map(value);
    final currency = JsonParser.map(json['default_currency']);
    final network = JsonParser.map(json['network']);
    return PlatformBillingAccountModel(
      id: JsonParser.intValue(json['billing_account_id']),
      accountNumber: JsonParser.string(json['account_number']),
      networkId: JsonParser.intValue(network['network_id']),
      networkName: JsonParser.nullableString(network['network_name']),
      legalName: JsonParser.nullableString(json['legal_name']),
      billingEmail: JsonParser.nullableString(json['billing_email']),
      status: BillingStatus.fromWire(JsonParser.nullableString(json['status'])),
      currency: currency.isEmpty
          ? null
          : PlatformBillingCurrencyModel.fromJson(currency),
    );
  }
}
