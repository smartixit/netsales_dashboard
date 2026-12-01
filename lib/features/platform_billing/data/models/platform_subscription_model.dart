import 'package:netsales_dashboard/core/enums/billing_status.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_duration_unit.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_end_behavior.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_start_trigger.dart';
import 'package:netsales_dashboard/core/enums/billing_trial_redemption_status.dart';
import 'package:netsales_dashboard/core/utils/json_parser.dart';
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

  factory PlatformSubscriptionModel.fromJson(
    dynamic value, {
    dynamic eventsValue,
  }) {
    final json = JsonParser.map(value);
    final plan = JsonParser.map(json['plan']);
    final currency = JsonParser.map(json['currency']);
    final redemption = JsonParser.map(json['trial_redemption']);
    final policy = JsonParser.map(redemption['policy_version']);

    return PlatformSubscriptionModel(
      id: JsonParser.intValue(json['billing_subscription_id']),
      status: BillingStatus.fromWire(JsonParser.nullableString(json['status'])),
      statusLabel: JsonParser.string(json['status_label']),
      planName: JsonParser.string(plan['name']),
      currencyCode: JsonParser.string(currency['code']),
      trialStart: JsonParser.nullableString(json['trial_start_at']),
      trialEnd: JsonParser.nullableString(json['trial_end_at']),
      currentPeriodEnd:
          JsonParser.nullableString(json['current_period_end']),
      trialRedemptionId: JsonParser.nullableInt(
        redemption['trial_redemption_id'],
      ),
      trialRedemptionStatus: JsonParser.nullableString(redemption['status']) == null
          ? null
          : BillingTrialRedemptionStatus.fromWire(
              JsonParser.nullableString(redemption['status']),
            ),
      trialDurationValue: JsonParser.nullableInt(
        policy['duration_value'],
      ),
      trialDurationUnit: JsonParser.nullableString(policy['duration_unit']) == null
          ? null
          : BillingTrialDurationUnit.fromWire(
              JsonParser.nullableString(policy['duration_unit']),
            ),
      trialStartTrigger: JsonParser.nullableString(policy['start_trigger']) == null
          ? null
          : BillingTrialStartTrigger.fromWire(
              JsonParser.nullableString(policy['start_trigger']),
            ),
      trialRequiresManualApproval:
          JsonParser.boolean(policy['requires_manual_approval']),
      trialEndBehavior: JsonParser.nullableString(policy['end_behavior']) == null
          ? null
          : BillingTrialEndBehavior.fromWire(
              JsonParser.nullableString(policy['end_behavior']),
            ),
      events: JsonParser.list(eventsValue ?? json['events'])
          .map((item) {
            final event = JsonParser.map(item);
            return PlatformSubscriptionEventEntity(
              eventType: JsonParser.string(event['event_type']),
              fromStatus:
                  JsonParser.nullableString(event['from_status']),
              toStatus: JsonParser.nullableString(event['to_status']),
              occurredAt: JsonParser.string(event['occurred_at']),
            );
          })
          .toList(growable: false),
    );
  }
}
