import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';

class PlatformDashboardOverviewModel extends PlatformDashboardOverviewEntity {
  const PlatformDashboardOverviewModel({
    required super.generatedAt,
    required super.timezone,
    required super.period,
    required super.metrics,
    required super.charts,
    required super.attention,
    required super.recentActivity,
  });

  factory PlatformDashboardOverviewModel.fromJson(Map<String, dynamic> json) {
    final metricsJson = _asMap(json['metrics']);
    final chartsJson = _asMap(json['charts']);
    final attentionJson = _asMap(json['attention']);
    final periodJson = _asMap(json['period']);

    final attention = <String, PlatformDashboardAttentionGroupEntity>{};
    for (final entry in attentionJson.entries) {
      final group = _asMap(entry.value);
      final items = group['items'] is List
          ? (group['items'] as List)
                .whereType<Map<dynamic, dynamic>>()
                .map(
                  (item) => PlatformDashboardAttentionItemEntity(
                    id: _asInt(item['id']),
                    title: _asString(item['title']),
                    subtitle: _asString(item['subtitle']),
                    routeKey: _asString(item['route_key']),
                    occurredAt: _asNullableString(item['occurred_at']),
                    dueAt: _asNullableString(item['due_at']),
                  ),
                )
                .toList(growable: false)
          : const <PlatformDashboardAttentionItemEntity>[];
      attention[entry.key] = PlatformDashboardAttentionGroupEntity(
        count: _asInt(group['count']),
        items: items,
      );
    }

    return PlatformDashboardOverviewModel(
      generatedAt: _asString(json['generated_at']),
      timezone: _asString(json['timezone'], fallback: 'Asia/Aden'),
      period: PlatformDashboardPeriodEntity(
        key: _asString(periodJson['key'], fallback: '30d'),
        days: _asInt(periodJson['days']),
        from: _asString(periodJson['from']),
        to: _asString(periodJson['to']),
      ),
      metrics: PlatformDashboardMetricsEntity(
        networks: metricsJson['networks'] is Map<dynamic, dynamic>
            ? _entityMetrics(_asMap(metricsJson['networks']))
            : null,
        pos: metricsJson['pos'] is Map<dynamic, dynamic>
            ? _entityMetrics(_asMap(metricsJson['pos']))
            : null,
        subscriptions: metricsJson['subscriptions'] is Map<dynamic, dynamic>
            ? _subscriptionMetrics(_asMap(metricsJson['subscriptions']))
            : null,
        support: metricsJson['support'] is Map<dynamic, dynamic>
            ? _supportMetrics(_asMap(metricsJson['support']))
            : null,
        sales: metricsJson['sales'] is Map<dynamic, dynamic>
            ? _salesMetrics(_asMap(metricsJson['sales']))
            : null,
        expenses: metricsJson['expenses'] is Map<dynamic, dynamic>
            ? _expenseMetrics(_asMap(metricsJson['expenses']))
            : null,
      ),
      charts: PlatformDashboardChartsEntity(
        subscriptionTrend: _trendPoints(
          chartsJson['subscription_trend'],
          labelKey: 'period',
        ),
        operationalActivity: _trendPoints(
          chartsJson['operational_activity'],
          labelKey: 'date',
        ),
        providerDistribution: _providerDistribution(
          chartsJson['provider_distribution'],
        ),
      ),
      attention: attention,
      recentActivity: _recentActivity(json['recent_activity']),
    );
  }

  static PlatformEntityStatusMetrics _entityMetrics(Map<String, dynamic> json) {
    return PlatformEntityStatusMetrics(
      total: _asInt(json['total']),
      active: _asInt(json['active']),
      pending: _asInt(json['pending']),
      inactive: _asInt(json['inactive']),
      rejected: _asInt(json['rejected']),
      banned: _asInt(json['banned']),
    );
  }

  static PlatformSubscriptionMetrics _subscriptionMetrics(
    Map<String, dynamic> json,
  ) {
    return PlatformSubscriptionMetrics(
      total: _asInt(json['total']),
      active: _asInt(json['active']),
      incomplete: _asInt(json['incomplete']),
      trialing: _asInt(json['trialing']),
      pastDue: _asInt(json['past_due']),
      suspended: _asInt(json['suspended']),
      expired: _asInt(json['expired']),
      expiringWithin7Days: _asInt(json['expiring_within_7_days']),
    );
  }

  static PlatformSupportMetrics _supportMetrics(Map<String, dynamic> json) {
    return PlatformSupportMetrics(
      totalTickets: _asInt(json['total_tickets']),
      unreadMessages: _asInt(json['unread_messages']),
    );
  }

  static PlatformSalesMetrics _salesMetrics(Map<String, dynamic> json) {
    return PlatformSalesMetrics(
      invoiceCount: _asInt(json['invoice_count']),
      totalAmount: _asString(json['total_amount'], fallback: '0.00'),
      paidAmount: _asString(json['paid_amount'], fallback: '0.00'),
      outstandingAmount: _asString(
        json['outstanding_amount'],
        fallback: '0.00',
      ),
    );
  }

  static PlatformExpenseMetrics _expenseMetrics(Map<String, dynamic> json) {
    return PlatformExpenseMetrics(
      count: _asInt(json['count']),
      totalAmount: _asString(json['total_amount'], fallback: '0.00'),
    );
  }

  static List<PlatformTrendPointEntity> _trendPoints(
    dynamic value, {
    required String labelKey,
  }) {
    if (value is! List) return const [];
    return value
        .whereType<Map<dynamic, dynamic>>()
        .map((item) {
          return PlatformTrendPointEntity(
            label: _asString(item[labelKey]),
            value: _asInt(item['value']),
          );
        })
        .toList(growable: false);
  }

  static List<PlatformProviderDistributionEntity> _providerDistribution(
    dynamic value,
  ) {
    if (value is! List) return const [];
    return value
        .whereType<Map<dynamic, dynamic>>()
        .map((item) {
          return PlatformProviderDistributionEntity(
            entity: _asString(item['entity']),
            status: _asString(item['status']),
            statusLabel: _asString(item['status_label']),
            value: _asInt(item['value']),
          );
        })
        .toList(growable: false);
  }

  static List<PlatformRecentActivityEntity> _recentActivity(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map<dynamic, dynamic>>()
        .map((item) {
          return PlatformRecentActivityEntity(
            id: _asInt(item['id']),
            title: _asString(item['title']),
            module: _asString(item['module']),
            entityType: _asString(item['entity_type']),
            entityId: item['entity_id'] == null
                ? null
                : _asInt(item['entity_id']),
            actorName: _asNullableString(item['actor_name']),
            occurredAt: _asNullableString(item['occurred_at']),
            source: _asString(item['source']),
          );
        })
        .toList(growable: false);
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map<dynamic, dynamic>) return Map<String, dynamic>.from(value);
    return const <String, dynamic>{};
  }

  static String _asString(dynamic value, {String fallback = '—'}) {
    if (value == null) return fallback;
    final string = value.toString();
    return string.isEmpty ? fallback : string;
  }

  static String? _asNullableString(dynamic value) {
    if (value == null) return null;
    final string = value.toString();
    return string.isEmpty ? null : string;
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
