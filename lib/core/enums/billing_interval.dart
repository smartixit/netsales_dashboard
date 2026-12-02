enum BillingInterval {
  day('DAY', 'يومي'),
  week('WEEK', 'أسبوعي'),
  month('MONTH', 'شهري'),
  year('YEAR', 'سنوي'),
  oneTime('ONE_TIME', 'مرة واحدة'),
  unknown('UNKNOWN', 'فترة غير معروفة');

  const BillingInterval(this.wireValue, this.label);

  final String wireValue;
  final String label;

  static BillingInterval fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return unknown;
    return values.firstWhere(
      (item) => item.wireValue == value,
      orElse: () => unknown,
    );
  }

  bool get isKnown => this != unknown;
}
