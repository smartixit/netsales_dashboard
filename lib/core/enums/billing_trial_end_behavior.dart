enum BillingTrialEndBehavior {
  createInvoice('CREATE_INVOICE', 'إصدار فاتورة وتحويل الاشتراك إلى مدفوع'),
  expire('EXPIRE', 'إنهاء الاشتراك دون إصدار فاتورة'),
  unknown('UNKNOWN', 'إجراء نهاية التجربة غير معروف');

  const BillingTrialEndBehavior(this.wireValue, this.label);

  final String wireValue;
  final String label;

  static BillingTrialEndBehavior fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return unknown;
    return values.firstWhere(
      (item) => item.wireValue == value,
      orElse: () => unknown,
    );
  }

  bool get isKnown => this != unknown;
}
