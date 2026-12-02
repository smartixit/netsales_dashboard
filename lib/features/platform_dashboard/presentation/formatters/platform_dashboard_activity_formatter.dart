import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';

/// Presentation labels for the fields returned by the existing platform
/// recent-activity contract. Unknown values are kept readable, not guessed.
abstract final class PlatformDashboardActivityFormatter {
  PlatformDashboardActivityFormatter._();

  static const Map<String, String> _moduleLabels = {
    'network': 'الشبكات',
    'networks': 'الشبكات',
    'platform_networks': 'الشبكات',
    'pos': 'نقاط البيع',
    'point_of_sale': 'نقاط البيع',
    'points_of_sale': 'نقاط البيع',
    'platform_pos': 'نقاط البيع',
    'subscription': 'الاشتراكات',
    'subscriptions': 'الاشتراكات',
    'billing': 'الفوترة',
    'invoices': 'الفواتير',
    'support': 'الدعم الفني',
    'support_tickets': 'الدعم الفني',
    'users': 'الحسابات والوصول',
    'user': 'الحسابات والوصول',
    'auth': 'الحسابات والوصول',
    'authentication': 'الحسابات والوصول',
    'settings': 'إعدادات المنصة',
    'system_settings': 'إعدادات المنصة',
    'system': 'النظام',
    'system_logs': 'سجلات النظام',
  };

  static const Map<String, String> _entityLabels = {
    'network': 'شبكة',
    'networks': 'شبكة',
    'pos': 'نقطة بيع',
    'point_of_sale': 'نقطة بيع',
    'pointofsale': 'نقطة بيع',
    'subscription': 'اشتراك',
    'invoice': 'فاتورة',
    'user': 'مستخدم',
    'support_ticket': 'تذكرة دعم',
    'ticket': 'تذكرة دعم',
    'payment': 'عملية دفع',
    'wallet': 'محفظة',
    'request': 'طلب',
    'trial_redemption': 'طلب تفعيل تجربة',
  };

  static const Map<String, String> _sourceLabels = {
    'api': 'واجهة النظام',
    'system': 'النظام',
    'platform_dashboard': 'لوحة المنصة',
    'mobile_app': 'تطبيق NetSales',
    'scheduled_task': 'مهمة مجدولة',
    'scheduler': 'مجدول المهام',
    'console': 'أوامر النظام',
    'worker': 'خدمة خلفية',
    'system_log': 'سجل النظام',
    'audit_log': 'سجل التدقيق',
  };

  static String moduleLabel(String value) =>
      _resolve(value, _moduleLabels, fallback: 'وحدة غير محددة');

  static String entityLabel(String value) =>
      _resolve(value, _entityLabels, fallback: 'عنصر مرتبط');

  static String sourceLabel(String value) =>
      _resolve(value, _sourceLabels, fallback: 'مصدر غير محدد');

  static String actorLabel(String? value) {
    if (value == null || value.trim().isEmpty) return 'غير محدد';
    return value.trim();
  }

  static String activityTitle(String value) {
    if (value.trim().isEmpty) return 'نشاط بدون وصف';
    return _humanize(value);
  }

  static String entityReference(PlatformRecentActivityEntity activity) {
    final hasType = activity.entityType.trim().isNotEmpty;
    final hasId = activity.entityId != null;
    if (!hasType && !hasId) return 'لا يوجد عنصر مرتبط';

    final label = hasType ? entityLabel(activity.entityType) : 'مرجع';
    return hasId ? '$label • #${activity.entityId}' : label;
  }

  static String activityDisplayValue(PlatformRecentActivityEntity activity) {
    final title = activityTitle(activity.title);
    final hasReference =
        activity.entityType.trim().isNotEmpty || activity.entityId != null;
    return hasReference ? '$title\n${entityReference(activity)}' : title;
  }

  static String _resolve(
    String value,
    Map<String, String> labels, {
    required String fallback,
  }) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return fallback;
    final key = trimmed.toLowerCase().replaceAll('-', '_');
    return labels[key] ?? _humanize(trimmed);
  }

  static String _humanize(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'غير محدد';
    if (RegExp(r'[\u0600-\u06FF]').hasMatch(trimmed)) return trimmed;

    return trimmed
        .replaceAllMapped(
          RegExp(r'([a-z0-9])([A-Z])'),
          (match) => '${match.group(1)} ${match.group(2)}',
        )
        .replaceAll(RegExp(r'[_./:-]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
