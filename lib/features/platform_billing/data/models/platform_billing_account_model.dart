import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_currency_model.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_json.dart';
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
    final json = PlatformBillingJson.map(value);
    final currency = PlatformBillingJson.map(json['default_currency']);
    final network = PlatformBillingJson.map(json['network']);
    return PlatformBillingAccountModel(
      id: PlatformBillingJson.integer(json['billing_account_id']),
      accountNumber: PlatformBillingJson.string(json['account_number']),
      networkId: PlatformBillingJson.integer(network['network_id']),
      networkName: PlatformBillingJson.nullableString(network['network_name']),
      legalName: PlatformBillingJson.nullableString(json['legal_name']),
      billingEmail: PlatformBillingJson.nullableString(json['billing_email']),
      status: PlatformBillingJson.string(json['status']),
      currency: currency.isEmpty
          ? null
          : PlatformBillingCurrencyModel.fromJson(currency),
    );
  }
}
