enum BillingTrialDurationUnit {
  hour('HOUR', 'ساعة'),
  day('DAY', 'يوم'),
  week('WEEK', 'أسبوع'),
  month('MONTH', 'شهر'),
  unknown('UNKNOWN', 'وحدة مدة غير معروفة');

  const BillingTrialDurationUnit(this.wireValue, this.label);

  final String wireValue;
  final String label;

  static BillingTrialDurationUnit fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return unknown;
    return values.firstWhere(
      (item) => item.wireValue == value,
      orElse: () => unknown,
    );
  }

  bool get isKnown => this != unknown;
}
