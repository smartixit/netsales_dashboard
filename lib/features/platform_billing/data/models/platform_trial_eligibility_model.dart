import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_json.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_trial_policy_model.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_trial_eligibility_entity.dart';

class PlatformTrialEligibilityModel extends PlatformTrialEligibilityEntity {
  const PlatformTrialEligibilityModel({
    required super.billingAccountId,
    required super.networkId,
    required super.networkName,
    required super.planId,
    required super.planVersionId,
    required super.planName,
    required super.priceId,
    required super.unitAmountMinor,
    required super.setupFeeMinor,
    required super.currencyCode,
    required super.currencySymbol,
    required super.decimalPlaces,
    required super.trialEligible,
    required super.trialReasonCode,
    required super.trialPolicy,
    required super.dunningReady,
    required super.purchaseReady,
    required super.purchaseBlockers,
    required super.existingSubscriptionId,
    required super.existingSubscriptionStatus,
  });

  factory PlatformTrialEligibilityModel.fromJson(dynamic value) {
    final json = PlatformBillingJson.map(value);
    final network = PlatformBillingJson.map(json['network']);
    final plan = PlatformBillingJson.map(json['plan']);
    final price = PlatformBillingJson.map(json['price']);
    final currency = PlatformBillingJson.map(json['currency']);
    final trial = PlatformBillingJson.map(json['trial']);
    final policy = PlatformBillingJson.map(trial['policy']);
    final dunning = PlatformBillingJson.map(json['dunning']);
    final existing = PlatformBillingJson.map(json['existing_subscription']);

    return PlatformTrialEligibilityModel(
      billingAccountId:
          PlatformBillingJson.integer(json['billing_account_id']),
      networkId: PlatformBillingJson.integer(network['network_id']),
      networkName: PlatformBillingJson.string(network['network_name']),
      planId: PlatformBillingJson.integer(plan['plan_id']),
      planVersionId: PlatformBillingJson.integer(plan['plan_version_id']),
      planName: PlatformBillingJson.string(plan['name']),
      priceId: PlatformBillingJson.integer(price['price_id']),
      unitAmountMinor: PlatformBillingJson.integer(price['unit_amount_minor']),
      setupFeeMinor: PlatformBillingJson.integer(price['setup_fee_minor']),
      currencyCode: PlatformBillingJson.string(currency['code']),
      currencySymbol: PlatformBillingJson.string(currency['symbol']),
      decimalPlaces: PlatformBillingJson.integer(currency['decimal_places']),
      trialEligible: PlatformBillingJson.boolean(trial['eligible']),
      trialReasonCode:
          PlatformBillingJson.nullableString(trial['reason_code']),
      trialPolicy: policy.isEmpty
          ? null
          : PlatformTrialPolicyModel.fromJson(policy),
      dunningReady: PlatformBillingJson.boolean(dunning['ready']),
      purchaseReady: PlatformBillingJson.boolean(json['purchase_ready']),
      purchaseBlockers: PlatformBillingJson.list(json['purchase_blockers'])
          .map((item) => item.toString())
          .toList(growable: false),
      existingSubscriptionId: PlatformBillingJson.nullableInteger(
        existing['billing_subscription_id'],
      ),
      existingSubscriptionStatus:
          PlatformBillingJson.nullableString(existing['status']),
    );
  }
}
