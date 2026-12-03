enum PlatformBillingRecordType {
  invoices,
  payments,
  refunds,
}

class PlatformBillingRecordEntity {
  const PlatformBillingRecordEntity({
    required this.id,
    required this.type,
    required this.reference,
    required this.status,
    required this.statusLabel,
    required this.amount,
    required this.amountMinor,
    required this.currencyCode,
    required this.occurredAt,
    required this.relatedReference,
    required this.summary,
  });

  final int id;
  final PlatformBillingRecordType type;
  final String reference;
  final String status;
  final String statusLabel;
  final String amount;
  final int amountMinor;
  final String currencyCode;
  final String? occurredAt;
  final String? relatedReference;
  final String? summary;
}
