import 'package:netsales_dashboard/core/presentation/enums/semantic_tone.dart';

enum BillingTrialRedemptionStatus {
  reserved('RESERVED', 'محجوزة بانتظار بدء التجربة', SemanticTone.info),
  pendingApproval('PENDING_APPROVAL', 'بانتظار موافقة المنصة', SemanticTone.warning),
  active('ACTIVE', 'تجربة قيد الاستخدام', SemanticTone.success),
  completed('COMPLETED', 'مكتملة', SemanticTone.neutral),
  expired('EXPIRED', 'منتهية', SemanticTone.neutral),
  revoked('REVOKED', 'ملغاة', SemanticTone.danger),
  unknown('UNKNOWN', 'حالة تجربة غير معروفة', SemanticTone.neutral);

  const BillingTrialRedemptionStatus(this.wireValue, this.label, this.tone);

  final String wireValue;
  final String label;
  final SemanticTone tone;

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
