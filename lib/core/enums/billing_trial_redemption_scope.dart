enum BillingTrialRedemptionScope {
  network('NETWORK', 'مرة واحدة للشبكة'),
  billingAccount('BILLING_ACCOUNT', 'مرة واحدة لحساب الفوترة'),
  product('PRODUCT', 'مرة واحدة للمنتج لكل شبكة'),
  unknown('UNKNOWN', 'نطاق استرداد غير معروف');

  const BillingTrialRedemptionScope(this.wireValue, this.label);

  final String wireValue;
  final String label;

  static BillingTrialRedemptionScope fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return unknown;
    return values.firstWhere(
      (item) => item.wireValue == value,
      orElse: () => unknown,
    );
  }

  bool get isKnown => this != unknown;
}
