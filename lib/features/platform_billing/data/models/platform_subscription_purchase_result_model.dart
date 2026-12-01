import 'package:netsales_dashboard/core/utils/json_parser.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_invoice_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_subscription_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/data/models/platform_subscription_model.dart';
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
  ]) =>
      PlatformSubscriptionModel.fromJson(
        value,
        eventsValue: eventsValue,
      );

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
