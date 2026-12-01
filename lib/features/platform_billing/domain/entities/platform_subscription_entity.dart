import 'package:netsales_dashboard/core/enums/billing_status.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_redemption_status.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_duration_unit.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_end_behavior.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_start_trigger.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_event_entity.dart';

class PlatformSubscriptionEntity {
  const PlatformSubscriptionEntity({
    required this.id,
    required this.status,
    required this.statusLabel,
    required this.planName,
    required this.currencyCode,
    required this.trialStart,
    required this.trialEnd,
    required this.currentPeriodEnd,
    required this.trialRedemptionId,
    required this.trialRedemptionStatus,
    required this.trialDurationValue,
    required this.trialDurationUnit,
    required this.trialStartTrigger,
    required this.trialRequiresManualApproval,
    required this.trialEndBehavior,
    required this.events,
  });

  final int id;
  final BillingStatus status;
  final String statusLabel;
  final String planName;
  final String currencyCode;
  final String? trialStart;
  final String? trialEnd;
  final String? currentPeriodEnd;
  final int? trialRedemptionId;
  final BillingTrialRedemptionStatus? trialRedemptionStatus;
  final int? trialDurationValue;
  final BillingTrialDurationUnit? trialDurationUnit;
  final BillingTrialStartTrigger? trialStartTrigger;
  final bool trialRequiresManualApproval;
  final BillingTrialEndBehavior? trialEndBehavior;
  final List<PlatformSubscriptionEventEntity> events;
}
