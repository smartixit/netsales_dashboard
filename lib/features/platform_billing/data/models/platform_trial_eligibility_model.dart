import 'package:netsales_dashboard/core/enums/billing_purchase_blocker.dart';
import 'package:netsales_dashboard/core/enums/billing_status.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_eligibility_reason.dart';
import 'package:netsales_dashboard/core/utils/json_parser.dart';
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
    final json = JsonParser.map(value);
    final network = JsonParser.map(json['network']);
    final plan = JsonParser.map(json['plan']);
    final price = JsonParser.map(json['price']);
    final currency = JsonParser.map(json['currency']);
    final trial = JsonParser.map(json['trial']);
    final policy = JsonParser.map(trial['policy']);
    final dunning = JsonParser.map(json['dunning']);
    final existing = JsonParser.map(json['existing_subscription']);

    return PlatformTrialEligibilityModel(
      billingAccountId:
          JsonParser.intValue(json['billing_account_id']),
      networkId: JsonParser.intValue(network['network_id']),
      networkName: JsonParser.string(network['network_name']),
      planId: JsonParser.intValue(plan['plan_id']),
      planVersionId: JsonParser.intValue(plan['plan_version_id']),
      planName: JsonParser.string(plan['name']),
      priceId: JsonParser.intValue(price['price_id']),
      unitAmountMinor: JsonParser.intValue(price['unit_amount_minor']),
      setupFeeMinor: JsonParser.intValue(price['setup_fee_minor']),
      currencyCode: JsonParser.string(currency['code']),
      currencySymbol: JsonParser.string(currency['symbol']),
      decimalPlaces: JsonParser.intValue(currency['decimal_places']),
      trialEligible: JsonParser.boolean(trial['eligible']),
      trialReasonCode: JsonParser.nullableString(trial['reason_code']) == null
          ? null
          : BillingTrialEligibilityReason.fromWire(
              JsonParser.nullableString(trial['reason_code']),
            ),
      trialPolicy: policy.isEmpty
          ? null
          : PlatformTrialPolicyModel.fromJson(policy),
      dunningReady: JsonParser.boolean(dunning['ready']),
      purchaseReady: JsonParser.boolean(json['purchase_ready']),
      purchaseBlockers: JsonParser.list(json['purchase_blockers'])
          .map((item) => BillingPurchaseBlocker.fromWire(item?.toString()))
          .toList(growable: false),
      existingSubscriptionId: JsonParser.nullableInt(
        existing['billing_subscription_id'],
      ),
      existingSubscriptionStatus: JsonParser.nullableString(existing['status']) == null
          ? null
          : BillingStatus.fromWire(JsonParser.nullableString(existing['status'])),
    );
  }
}
