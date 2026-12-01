import 'package:flutter_test/flutter_test.dart';
import 'package:netsales_dashboard/features/platform_dashboard/data/models/platform_dashboard_overview_model.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';

void main() {
  group('PlatformDashboardOverviewModel', () {
    test(
      'parses permission-filtered metrics without inventing absent sections',
      () {
        final model = PlatformDashboardOverviewModel.fromJson({
          'generated_at': '2026-12-01T10:00:00+03:00',
          'timezone': 'Asia/Aden',
          'period': {
            'key': '30d',
            'days': 30,
            'from': '2026-11-02T00:00:00+03:00',
            'to': '2026-12-01T10:00:00+03:00',
          },
          'metrics': {
            'networks': {
              'total': 12,
              'active': 8,
              'pending': 2,
              'inactive': 1,
              'rejected': 1,
              'banned': 0,
            },
            'sales': {
              'invoice_count': 19,
              'total_amount': '1250.375',
              'paid_amount': '1000.125',
              'outstanding_amount': '250.250',
            },
          },
          'charts': {
            'subscription_trend': [
              {'period': '2026-11-30', 'value': 3},
            ],
            'provider_distribution': [
              {
                'entity': 'network',
                'status': 'ACTIVE',
                'status_label': 'نشط',
                'value': 8,
              },
            ],
            'operational_activity': [
              {'date': '2026-11-30', 'value': 4},
            ],
          },
          'attention': {
            'pending_networks': {
              'count': 2,
              'items': [
                {
                  'id': 7,
                  'title': 'شبكة تجريبية',
                  'subtitle': 'طلب اعتماد مزود شبكة',
                  'route_key': 'networks',
                  'occurred_at': '2026-11-30T12:00:00+03:00',
                  'due_at': null,
                },
              ],
            },
          },
          'recent_activity': [
            {
              'id': 11,
              'title': 'إنشاء شبكة',
              'module': 'networks',
              'entity_type': 'network',
              'entity_id': 7,
              'actor_name': 'مشرف',
              'occurred_at': '2026-11-30T12:00:00+03:00',
              'source': 'system_log',
            },
          ],
        });

        expect(model.metrics.networks?.total, 12);
        expect(model.metrics.pos, isNull);
        expect(model.metrics.subscriptions, isNull);
        expect(model.metrics.sales?.totalAmount, '1250.375');
        expect(model.metrics.sales?.paidAmount, '1000.125');
        expect(model.charts.subscriptionTrend.single.value, 3);
        expect(model.charts.operationalActivity.single.label, '2026-11-30');
        expect(model.charts.providerDistribution.single.statusLabel, 'نشط');
        expect(
          model.attention['pending_networks']?.items.single.routeKey,
          'networks',
        );
        expect(model.recentActivity.single.entityId, 7);
        expect(model.timezone, 'Asia/Aden');
      },
    );

    test('supports all server-defined periods and safe fallback', () {
      expect(
        PlatformDashboardPeriod.fromValue('7d'),
        PlatformDashboardPeriod.days7,
      );
      expect(
        PlatformDashboardPeriod.fromValue('30d'),
        PlatformDashboardPeriod.days30,
      );
      expect(
        PlatformDashboardPeriod.fromValue('90d'),
        PlatformDashboardPeriod.days90,
      );
      expect(
        PlatformDashboardPeriod.fromValue('12m'),
        PlatformDashboardPeriod.months12,
      );
      expect(
        PlatformDashboardPeriod.fromValue('unknown'),
        PlatformDashboardPeriod.days30,
      );
    });
  });
}
