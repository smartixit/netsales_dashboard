import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_json.dart';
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
  });

  factory PlatformTrialPolicyModel.fromJson(dynamic value) {
    final json = PlatformBillingJson.map(value);
    return PlatformTrialPolicyModel(
      versionNumber: PlatformBillingJson.integer(json['version_number']),
      durationValue: PlatformBillingJson.integer(json['duration_value']),
      durationUnit: PlatformBillingJson.string(json['duration_unit']),
      startTrigger: PlatformBillingJson.string(json['start_trigger']),
      requiresManualApproval:
          PlatformBillingJson.boolean(json['requires_manual_approval']),
      endBehavior: PlatformBillingJson.string(json['end_behavior']),
      entitlementMode: PlatformBillingJson.string(json['entitlement_mode']),
    );
  }
}
