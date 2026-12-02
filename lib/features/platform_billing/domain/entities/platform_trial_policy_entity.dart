import 'package:netsales_dashboard/core/enums/billing_trial_duration_unit.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_end_behavior.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_eligibility_mode.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_entitlement_mode.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_redemption_scope.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_start_trigger.dart';

class PlatformTrialPolicyEntity {
  const PlatformTrialPolicyEntity({
    required this.versionNumber,
    required this.durationValue,
    required this.durationUnit,
    required this.startTrigger,
    required this.requiresManualApproval,
    required this.endBehavior,
    required this.entitlementMode,
    required this.eligibilityMode,
    required this.redemptionScope,
  });
  final int versionNumber;
  final int durationValue;
  final BillingTrialDurationUnit durationUnit;
  final BillingTrialStartTrigger startTrigger;
  final bool requiresManualApproval;
  final BillingTrialEndBehavior endBehavior;
  final BillingTrialEntitlementMode entitlementMode;
  final BillingTrialEligibilityMode eligibilityMode;
  final BillingTrialRedemptionScope redemptionScope;
}
