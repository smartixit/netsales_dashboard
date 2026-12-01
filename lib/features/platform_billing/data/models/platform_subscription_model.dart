import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_json.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_event_entity.dart';

class PlatformSubscriptionModel extends PlatformSubscriptionEntity {
  const PlatformSubscriptionModel({
    required super.id,
    required super.status,
    required super.statusLabel,
    required super.planName,
    required super.currencyCode,
    required super.trialStart,
    required super.trialEnd,
    required super.currentPeriodEnd,
    required super.trialRedemptionId,
    required super.trialRedemptionStatus,
    required super.trialDurationValue,
    required super.trialDurationUnit,
    required super.trialStartTrigger,
    required super.trialRequiresManualApproval,
    required super.trialEndBehavior,
    required super.events,
  });

  factory PlatformSubscriptionModel.fromJson(dynamic value) {
    final json = PlatformBillingJson.map(value);
    final plan = PlatformBillingJson.map(json['plan']);
    final currency = PlatformBillingJson.map(json['currency']);
    final redemption = PlatformBillingJson.map(json['trial_redemption']);
    final policy = PlatformBillingJson.map(redemption['policy_version']);

    return PlatformSubscriptionModel(
      id: PlatformBillingJson.integer(json['billing_subscription_id']),
      status: PlatformBillingJson.string(json['status']),
      statusLabel: PlatformBillingJson.string(json['status_label']),
      planName: PlatformBillingJson.string(plan['name']),
      currencyCode: PlatformBillingJson.string(currency['code']),
      trialStart: PlatformBillingJson.nullableString(json['trial_start_at']),
      trialEnd: PlatformBillingJson.nullableString(json['trial_end_at']),
      currentPeriodEnd:
          PlatformBillingJson.nullableString(json['current_period_end']),
      trialRedemptionId: PlatformBillingJson.nullableInteger(
        redemption['trial_redemption_id'],
      ),
      trialRedemptionStatus:
          PlatformBillingJson.nullableString(redemption['status']),
      trialDurationValue: PlatformBillingJson.nullableInteger(
        policy['duration_value'],
      ),
      trialDurationUnit:
          PlatformBillingJson.nullableString(policy['duration_unit']),
      trialStartTrigger:
          PlatformBillingJson.nullableString(policy['start_trigger']),
      trialRequiresManualApproval:
          PlatformBillingJson.boolean(policy['requires_manual_approval']),
      trialEndBehavior:
          PlatformBillingJson.nullableString(policy['end_behavior']),
      events: PlatformBillingJson.list(json['events'])
          .map((item) {
            final event = PlatformBillingJson.map(item);
            return PlatformSubscriptionEventEntity(
              eventType: PlatformBillingJson.string(event['event_type']),
              fromStatus:
                  PlatformBillingJson.nullableString(event['from_status']),
              toStatus: PlatformBillingJson.nullableString(event['to_status']),
              occurredAt: PlatformBillingJson.string(event['occurred_at']),
            );
          })
          .toList(growable: false),
    );
  }
}
