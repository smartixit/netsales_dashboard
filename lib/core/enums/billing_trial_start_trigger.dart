enum BillingTrialStartTrigger {
  purchase('PURCHASE', 'عند شراء الاشتراك'),
  firstActivation('FIRST_ACTIVATION', 'عند أول استخدام فعلي للخدمة'),
  unknown('UNKNOWN', 'موعد بدء غير معروف');

  const BillingTrialStartTrigger(this.wireValue, this.label);

  final String wireValue;
  final String label;

  static BillingTrialStartTrigger fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return unknown;
    return values.firstWhere(
      (item) => item.wireValue == value,
      orElse: () => unknown,
    );
  }

  bool get isKnown => this != unknown;
}
