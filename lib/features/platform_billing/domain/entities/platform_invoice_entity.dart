class PlatformInvoiceEntity {
  const PlatformInvoiceEntity({
    required this.id,
    required this.number,
    required this.status,
    required this.statusLabel,
    required this.currencyCode,
    required this.total,
    required this.paid,
    required this.remaining,
    required this.dueOn,
  });

  final int id;
  final String number;
  final String status;
  final String statusLabel;
  final String currencyCode;
  final String total;
  final String paid;
  final String remaining;
  final String? dueOn;
}
