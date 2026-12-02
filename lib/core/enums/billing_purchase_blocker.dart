enum BillingPurchaseBlocker {
  dunningPolicyUnavailable(
    'DUNNING_POLICY_UNAVAILABLE',
    'سياسة معالجة التعثر غير منشورة أو غير مفعلة.',
  ),
  networkSubscriptionAlreadyExists(
    'NETWORK_SUBSCRIPTION_ALREADY_EXISTS',
    'للشبكة اشتراك قائم يمنع إنشاء اشتراك موازٍ.',
  ),
  unknown('UNKNOWN', 'تعذر الشراء بسبب قيد تجاري غير معروف');

  const BillingPurchaseBlocker(this.wireValue, this.label);

  final String wireValue;
  final String label;

  static BillingPurchaseBlocker fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return unknown;
    return values.firstWhere(
      (item) => item.wireValue == value,
      orElse: () => unknown,
    );
  }

  bool get isKnown => this != unknown;
}
