import 'package:netsales_dashboard/core/utils/json_parser.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_invoice_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_event_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_purchase_result_entity.dart';

class PlatformSubscriptionPurchaseResultModel
    extends PlatformSubscriptionPurchaseResultEntity {
  const PlatformSubscriptionPurchaseResultModel({
    required super.subscription,
    required super.invoice,
  });

  factory PlatformSubscriptionPurchaseResultModel.fromPurchaseJson(
    dynamic value,
  ) {
    final json = JsonParser.map(value);
    return PlatformSubscriptionPurchaseResultModel(
      subscription: _subscription(json['subscription']),
      invoice: json['invoice'] == null ? null : _invoice(json['invoice']),
    );
  }

  factory PlatformSubscriptionPurchaseResultModel.fromDetailsJson(
    dynamic value,
  ) {
    final json = JsonParser.map(value);
    return PlatformSubscriptionPurchaseResultModel(
      subscription: _subscription(json['subscription'], json['events']),
      invoice: null,
    );
  }

  static PlatformSubscriptionEntity _subscription(
    dynamic value, [
    dynamic eventsValue,
  ]) {
    final json = JsonParser.map(value);
    final plan = JsonParser.map(json['plan']);
    final currency = JsonParser.map(json['currency']);
    final redemption = JsonParser.map(json['trial_redemption']);
    final policy = JsonParser.map(redemption['policy_version']);
    final events = JsonParser.list(eventsValue)
        .map((item) {
          final event = JsonParser.map(item);
          return PlatformSubscriptionEventEntity(
            eventType: JsonParser.string(event['event_type']),
            fromStatus: JsonParser.nullableString(event['from_status']),
            toStatus: JsonParser.nullableString(event['to_status']),
            occurredAt: JsonParser.string(event['occurred_at']),
          );
        })
        .toList(growable: false);

    return PlatformSubscriptionEntity(
      id: JsonParser.intValue(json['billing_subscription_id']),
      status: JsonParser.string(json['status']),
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
      trialRedemptionStatus:
          JsonParser.nullableString(redemption['status']),
      trialDurationValue: JsonParser.nullableInt(
        policy['duration_value'],
      ),
      trialDurationUnit:
          JsonParser.nullableString(policy['duration_unit']),
      trialStartTrigger:
          JsonParser.nullableString(policy['start_trigger']),
      trialRequiresManualApproval:
          JsonParser.boolean(policy['requires_manual_approval']),
      trialEndBehavior:
          JsonParser.nullableString(policy['end_behavior']),
      events: events,
    );
  }

  static PlatformInvoiceEntity _invoice(dynamic value) {
    final json = JsonParser.map(value);
    final currency = JsonParser.map(json['currency']);
    return PlatformInvoiceEntity(
      id: JsonParser.intValue(json['invoice_id']),
      number: JsonParser.string(json['invoice_number']),
      status: JsonParser.string(json['status']),
      statusLabel: JsonParser.string(json['status_label']),
      currencyCode: JsonParser.string(currency['code']),
      total: JsonParser.string(json['total']),
      paid: JsonParser.string(json['paid']),
      remaining: JsonParser.string(json['remaining']),
      dueOn: JsonParser.nullableString(json['due_on']),
    );
  }
}
