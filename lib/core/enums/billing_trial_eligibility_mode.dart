enum BillingTrialEligibilityMode {
  any('ANY', 'جميع العملاء'),
  newNetwork('NEW_NETWORK', 'الشبكات التي لم تشترك من قبل'),
  newBillingAccount('NEW_BILLING_ACCOUNT', 'حسابات الفوترة الجديدة فقط'),
  unknown('UNKNOWN', 'نمط أهلية غير معروف');

  const BillingTrialEligibilityMode(this.wireValue, this.label);

  final String wireValue;
  final String label;

  static BillingTrialEligibilityMode fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return unknown;
    return values.firstWhere(
      (item) => item.wireValue == value,
      orElse: () => unknown,
    );
  }

  bool get isKnown => this != unknown;
}
