import 'package:netsales_dashboard/core/utils/json_parser.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_record_entity.dart';

class PlatformBillingRecordModel extends PlatformBillingRecordEntity {
  const PlatformBillingRecordModel({
    required super.id,
    required super.type,
    required super.reference,
    required super.status,
    required super.statusLabel,
    required super.amount,
    required super.amountMinor,
    required super.currencyCode,
    required super.occurredAt,
    required super.relatedReference,
    required super.summary,
  });

  factory PlatformBillingRecordModel.fromInvoiceJson(dynamic value) {
    final json = JsonParser.map(value);
    final currency = JsonParser.map(json['currency']);
    final remaining = JsonParser.nullableString(json['remaining']);
    final paid = JsonParser.nullableString(json['paid']);
    return PlatformBillingRecordModel(
      id: JsonParser.intValue(json['invoice_id']),
      type: PlatformBillingRecordType.invoices,
      reference: JsonParser.string(json['invoice_number'], fallback: 'فاتورة'),
      status: JsonParser.string(json['status']),
      statusLabel: JsonParser.string(json['status_label']),
      amount: JsonParser.string(json['total']),
      amountMinor: JsonParser.intValue(json['total_minor']),
      currencyCode: JsonParser.string(currency['code'], fallback: '—'),
      occurredAt: JsonParser.nullableString(json['issued_on']) ??
          JsonParser.nullableString(json['created_at']),
      relatedReference: JsonParser.nullableString(json['due_on']),
      summary: remaining == null
          ? null
          : 'المتبقي $remaining · المسدد ${paid ?? '0'}',
    );
  }

  factory PlatformBillingRecordModel.fromPaymentJson(dynamic value) {
    final json = JsonParser.map(value);
    final currency = JsonParser.map(json['currency']);
    final paymentMethod = JsonParser.map(json['payment_method']);
    return PlatformBillingRecordModel(
      id: JsonParser.intValue(json['payment_id']),
      type: PlatformBillingRecordType.payments,
      reference: JsonParser.string(
        json['payment_reference'],
        fallback: JsonParser.string(json['external_reference'], fallback: 'تحصيل'),
      ),
      status: JsonParser.string(json['status']),
      statusLabel: JsonParser.string(json['status_label']),
      amount: JsonParser.string(json['amount']),
      amountMinor: JsonParser.intValue(json['amount_minor']),
      currencyCode: JsonParser.string(currency['code'], fallback: '—'),
      occurredAt: JsonParser.nullableString(json['received_at']) ??
          JsonParser.nullableString(json['verified_at']),
      relatedReference: JsonParser.nullableString(json['invoice_number']),
      summary: JsonParser.nullableString(paymentMethod['name']) ??
          JsonParser.nullableString(json['external_reference']),
    );
  }

  factory PlatformBillingRecordModel.fromRefundJson(dynamic value) {
    final json = JsonParser.map(value);
    final currency = JsonParser.map(json['currency']);
    return PlatformBillingRecordModel(
      id: JsonParser.intValue(json['refund_id']),
      type: PlatformBillingRecordType.refunds,
      reference: JsonParser.string(json['refund_reference'], fallback: 'استرداد'),
      status: JsonParser.string(json['status']),
      statusLabel: JsonParser.string(json['status']),
      amount: JsonParser.string(json['amount']),
      amountMinor: JsonParser.intValue(json['amount_minor']),
      currencyCode: JsonParser.string(currency['code'], fallback: '—'),
      occurredAt: JsonParser.nullableString(json['processed_at']),
      relatedReference: JsonParser.nullableString(json['invoice_number']) ??
          JsonParser.nullableString(json['payment_reference']),
      summary: JsonParser.nullableString(json['reason']) ??
          JsonParser.nullableString(json['credit_note_number']),
    );
  }
}
