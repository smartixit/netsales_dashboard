import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/formatters/platform_dashboard_activity_formatter.dart';

void main() {
  group('PlatformDashboardActivityFormatter', () {
    const activity = PlatformRecentActivityEntity(
      id: 11,
      title: 'إنشاء شبكة',
      module: 'networks',
      entityType: 'network',
      entityId: 7,
      actorName: 'مشرف',
      occurredAt: '2026-11-30T12:00:00+03:00',
      source: 'system_log',
    );

    test('presents the server activity fields in readable Arabic', () {
      expect(
        PlatformDashboardActivityFormatter.moduleLabel(activity.module),
        'الشبكات',
      );
      expect(
        PlatformDashboardActivityFormatter.entityReference(activity),
        'شبكة • #7',
      );
      expect(
        PlatformDashboardActivityFormatter.sourceLabel(activity.source),
        'سجل النظام',
      );
      expect(
        PlatformDashboardActivityFormatter.actorLabel(activity.actorName),
        'مشرف',
      );
      expect(
        PlatformDashboardActivityFormatter.activityDisplayValue(activity),
        'إنشاء شبكة\nشبكة • #7',
      );
    });

    test('handles missing metadata without exposing technical null values', () {
      const incomplete = PlatformRecentActivityEntity(
        id: 12,
        title: '',
        module: '',
        entityType: '',
        actorName: null,
        occurredAt: null,
        source: '',
      );

      expect(
        PlatformDashboardActivityFormatter.activityTitle(incomplete.title),
        'نشاط بدون وصف',
      );
      expect(
        PlatformDashboardActivityFormatter.moduleLabel(incomplete.module),
        'وحدة غير محددة',
      );
      expect(
        PlatformDashboardActivityFormatter.actorLabel(incomplete.actorName),
        'غير محدد',
      );
      expect(
        PlatformDashboardActivityFormatter.sourceLabel(incomplete.source),
        'مصدر غير محدد',
      );
      expect(
        PlatformDashboardActivityFormatter.entityReference(incomplete),
        'لا يوجد عنصر مرتبط',
      );
    });

    test('humanizes unknown technical keys instead of showing underscores', () {
      expect(
        PlatformDashboardActivityFormatter.moduleLabel('custom_moduleName'),
        'custom module Name',
      );
    });
  });
}
