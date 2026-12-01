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
  });

  factory PlatformTrialPolicyModel.fromJson(dynamic value) {
    final json = JsonParser.map(value);
    return PlatformTrialPolicyModel(
      versionNumber: JsonParser.intValue(json['version_number']),
      durationValue: JsonParser.intValue(json['duration_value']),
      durationUnit: JsonParser.string(json['duration_unit']),
      startTrigger: JsonParser.string(json['start_trigger']),
      requiresManualApproval:
          JsonParser.boolean(json['requires_manual_approval']),
      endBehavior: JsonParser.string(json['end_behavior']),
      entitlementMode: JsonParser.string(json['entitlement_mode']),
    );
  }
}
