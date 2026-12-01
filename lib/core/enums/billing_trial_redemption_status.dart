enum BillingTrialRedemptionStatus {
  reserved('RESERVED', 'محجوزة بانتظار بدء التجربة'),
  pendingApproval('PENDING_APPROVAL', 'بانتظار موافقة المنصة'),
  active('ACTIVE', 'تجربة قيد الاستخدام'),
  completed('COMPLETED', 'مكتملة'),
  revoked('REVOKED', 'ملغاة'),
  unknown('UNKNOWN', 'حالة تجربة غير معروفة');

  const BillingTrialRedemptionStatus(this.wireValue, this.label);

  final String wireValue;
  final String label;

  static BillingTrialRedemptionStatus fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return unknown;
    return values.firstWhere(
      (item) => item.wireValue == value,
      orElse: () => unknown,
    );
  }

  bool get isKnown => this != unknown;
}
