enum BillingTrialEligibilityReason {
  notAvailable('TRIAL_NOT_AVAILABLE', 'لا توجد تجربة متاحة لهذا السعر'),
  alreadyRedeemed('TRIAL_ALREADY_REDEEMED', 'سبق استخدام أهلية التجربة'),
  unknown('UNKNOWN', 'سبب أهلية التجربة غير معروف');

  const BillingTrialEligibilityReason(this.wireValue, this.label);

  final String wireValue;
  final String label;

  static BillingTrialEligibilityReason fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return unknown;
    return values.firstWhere(
      (item) => item.wireValue == value,
      orElse: () => unknown,
    );
  }

  bool get isKnown => this != unknown;
}
