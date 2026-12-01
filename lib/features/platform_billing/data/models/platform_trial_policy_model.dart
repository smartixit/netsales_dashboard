import 'package:netsales_dashboard/core/enums/billing_trial_duration_unit.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_eligibility_mode.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_end_behavior.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_entitlement_mode.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_start_trigger.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_redemption_scope.dart';
import 'package:netsales_dashboard/core/utils/json_parser.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_trial_policy_entity.dart';

class PlatformTrialPolicyModel extends PlatformTrialPolicyEntity {
  const PlatformTrialPolicyModel({
    required super.versionNumber,
    required super.durationValue,
    required super.durationUnit,
    required super.startTrigger,
    required super.requiresManualApproval,
    required super.endBehavior,
    required super.entitlementMode,
    required super.eligibilityMode,
    required super.redemptionScope,
  });

  factory PlatformTrialPolicyModel.fromJson(dynamic value) {
    final json = JsonParser.map(value);
    return PlatformTrialPolicyModel(
      versionNumber: JsonParser.intValue(json['version_number']),
      durationValue: JsonParser.intValue(json['duration_value']),
      durationUnit: BillingTrialDurationUnit.fromWire(JsonParser.nullableString(json['duration_unit'])),
      startTrigger: BillingTrialStartTrigger.fromWire(JsonParser.nullableString(json['start_trigger'])),
      requiresManualApproval:
          JsonParser.boolean(json['requires_manual_approval']),
      endBehavior: BillingTrialEndBehavior.fromWire(JsonParser.nullableString(json['end_behavior'])),
      entitlementMode: BillingTrialEntitlementMode.fromWire(JsonParser.nullableString(json['entitlement_mode'])),
      eligibilityMode: BillingTrialEligibilityMode.fromWire(JsonParser.nullableString(json['eligibility_mode'])),
      redemptionScope: BillingTrialRedemptionScope.fromWire(JsonParser.nullableString(json['redemption_scope'])),
    );
  }
}
