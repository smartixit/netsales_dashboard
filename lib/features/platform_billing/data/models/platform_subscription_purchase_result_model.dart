import 'package:netsales_dashboard/features/platform_billing/data/models/platform_billing_json.dart';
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
    final json = PlatformBillingJson.map(value);
    return PlatformSubscriptionPurchaseResultModel(
      subscription: _subscription(json['subscription']),
      invoice: json['invoice'] == null ? null : _invoice(json['invoice']),
    );
  }

  factory PlatformSubscriptionPurchaseResultModel.fromDetailsJson(
    dynamic value,
  ) {
    final json = PlatformBillingJson.map(value);
    return PlatformSubscriptionPurchaseResultModel(
      subscription: _subscription(json['subscription'], json['events']),
      invoice: null,
    );
  }

  static PlatformSubscriptionEntity _subscription(
    dynamic value, [
    dynamic eventsValue,
  ]) {
    final json = PlatformBillingJson.map(value);
    final plan = PlatformBillingJson.map(json['plan']);
    final currency = PlatformBillingJson.map(json['currency']);
    final redemption = PlatformBillingJson.map(json['trial_redemption']);
    final policy = PlatformBillingJson.map(redemption['policy_version']);
    final events = PlatformBillingJson.list(eventsValue)
        .map((item) {
          final event = PlatformBillingJson.map(item);
          return PlatformSubscriptionEventEntity(
            eventType: PlatformBillingJson.string(event['event_type']),
            fromStatus: PlatformBillingJson.nullableString(event['from_status']),
            toStatus: PlatformBillingJson.nullableString(event['to_status']),
            occurredAt: PlatformBillingJson.string(event['occurred_at']),
          );
        })
        .toList(growable: false);

    return PlatformSubscriptionEntity(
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
      events: events,
    );
  }

  static PlatformInvoiceEntity _invoice(dynamic value) {
    final json = PlatformBillingJson.map(value);
    final currency = PlatformBillingJson.map(json['currency']);
    return PlatformInvoiceEntity(
      id: PlatformBillingJson.integer(json['invoice_id']),
      number: PlatformBillingJson.string(json['invoice_number']),
      status: PlatformBillingJson.string(json['status']),
      statusLabel: PlatformBillingJson.string(json['status_label']),
      currencyCode: PlatformBillingJson.string(currency['code']),
      total: PlatformBillingJson.string(json['total']),
      paid: PlatformBillingJson.string(json['paid']),
      remaining: PlatformBillingJson.string(json['remaining']),
      dueOn: PlatformBillingJson.nullableString(json['due_on']),
    );
  }
}
