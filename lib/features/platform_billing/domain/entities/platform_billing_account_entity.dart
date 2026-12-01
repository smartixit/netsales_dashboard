import 'package:netsales_dashboard/core/enums/billing_status.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_currency_entity.dart';

class PlatformBillingAccountEntity {
  const PlatformBillingAccountEntity({
    required this.id,
    required this.accountNumber,
    required this.networkId,
    required this.networkName,
    required this.legalName,
    required this.billingEmail,
    required this.status,
    required this.currency,
  });

  final int id;
  final String accountNumber;
  final int networkId;
  final String? networkName;
  final String? legalName;
  final String? billingEmail;
  final BillingStatus status;
  final PlatformBillingCurrencyEntity? currency;
}
