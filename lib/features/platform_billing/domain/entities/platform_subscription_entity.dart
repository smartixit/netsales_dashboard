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
  final String status;
  final String statusLabel;
  final String planName;
  final String currencyCode;
  final String? trialStart;
  final String? trialEnd;
  final String? currentPeriodEnd;
  final int? trialRedemptionId;
  final String? trialRedemptionStatus;
  final int? trialDurationValue;
  final String? trialDurationUnit;
  final String? trialStartTrigger;
  final bool trialRequiresManualApproval;
  final String? trialEndBehavior;
  final List<PlatformSubscriptionEventEntity> events;
}
