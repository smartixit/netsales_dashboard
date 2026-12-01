import 'package:netsales_dashboard/core/presentation/enums/semantic_tone.dart';

enum BillingPlanVersionStatus {
  draft('DRAFT', 'مسودة', SemanticTone.neutral),
  published('PUBLISHED', 'منشورة', SemanticTone.success),
  archived('ARCHIVED', 'مؤرشفة', SemanticTone.neutral),
  unknown('UNKNOWN', 'حالة إصدار غير معروفة', SemanticTone.neutral);

  const BillingPlanVersionStatus(this.wireValue, this.label, this.tone);

  final String wireValue;
  final String label;
  final SemanticTone tone;

  static BillingPlanVersionStatus fromWire(String? raw) {
    final value = raw?.trim();
    if (value == null || value.isEmpty) return unknown;
    return values.firstWhere(
      (item) => item.wireValue == value,
      orElse: () => unknown,
    );
  }

  bool get isKnown => this != unknown;
}
