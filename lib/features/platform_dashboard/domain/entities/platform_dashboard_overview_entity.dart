enum PlatformDashboardPeriod {
  days7('7d', 'آخر 7 أيام'),
  days30('30d', 'آخر 30 يوماً'),
  days90('90d', 'آخر 90 يوماً'),
  months12('12m', 'آخر 12 شهراً');

  const PlatformDashboardPeriod(this.value, this.label);

  final String value;
  final String label;

  static PlatformDashboardPeriod fromValue(String value) {
    return PlatformDashboardPeriod.values.firstWhere(
      (period) => period.value == value,
      orElse: () => PlatformDashboardPeriod.days30,
    );
  }
}

class PlatformDashboardPeriodEntity {
  const PlatformDashboardPeriodEntity({
    required this.key,
    required this.days,
    required this.from,
    required this.to,
  });

  final String key;
  final int days;
  final String from;
  final String to;
}

class PlatformEntityStatusMetrics {
  const PlatformEntityStatusMetrics({
    required this.total,
    required this.active,
    required this.pending,
    required this.inactive,
    required this.rejected,
    required this.banned,
  });

  final int total;
  final int active;
  final int pending;
  final int inactive;
  final int rejected;
  final int banned;
}

class PlatformSubscriptionMetrics {
  const PlatformSubscriptionMetrics({
    required this.total,
    required this.active,
    required this.incomplete,
    required this.trialing,
    required this.pastDue,
    required this.suspended,
    required this.expired,
    required this.expiringWithin7Days,
  });

  final int total;
  final int active;
  final int incomplete;
  final int trialing;
  final int pastDue;
  final int suspended;
  final int expired;
  final int expiringWithin7Days;
}

class PlatformSupportMetrics {
  const PlatformSupportMetrics({
    required this.totalTickets,
    required this.unreadMessages,
  });

  final int totalTickets;
  final int unreadMessages;
}

class PlatformSalesMetrics {
  const PlatformSalesMetrics({
    required this.invoiceCount,
    required this.totalAmount,
    required this.paidAmount,
    required this.outstandingAmount,
  });

  final int invoiceCount;
  final String totalAmount;
  final String paidAmount;
  final String outstandingAmount;
}

class PlatformExpenseMetrics {
  const PlatformExpenseMetrics({
    required this.count,
    required this.totalAmount,
  });

  final int count;
  final String totalAmount;
}

class PlatformDashboardMetricsEntity {
  const PlatformDashboardMetricsEntity({
    this.networks,
    this.pos,
    this.subscriptions,
    this.support,
    this.sales,
    this.expenses,
  });

  final PlatformEntityStatusMetrics? networks;
  final PlatformEntityStatusMetrics? pos;
  final PlatformSubscriptionMetrics? subscriptions;
  final PlatformSupportMetrics? support;
  final PlatformSalesMetrics? sales;
  final PlatformExpenseMetrics? expenses;
}

class PlatformTrendPointEntity {
  const PlatformTrendPointEntity({
    required this.label,
    required this.value,
  });

  final String label;
  final int value;
}

class PlatformProviderDistributionEntity {
  const PlatformProviderDistributionEntity({
    required this.entity,
    required this.status,
    required this.statusLabel,
    required this.value,
  });

  final String entity;
  final String status;
  final String statusLabel;
  final int value;
}

class PlatformDashboardChartsEntity {
  const PlatformDashboardChartsEntity({
    this.subscriptionTrend = const [],
    this.operationalActivity = const [],
    this.providerDistribution = const [],
  });

  final List<PlatformTrendPointEntity> subscriptionTrend;
  final List<PlatformTrendPointEntity> operationalActivity;
  final List<PlatformProviderDistributionEntity> providerDistribution;
}

class PlatformDashboardAttentionItemEntity {
  const PlatformDashboardAttentionItemEntity({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.routeKey,
    this.occurredAt,
    this.dueAt,
  });

  final int id;
  final String title;
  final String subtitle;
  final String routeKey;
  final String? occurredAt;
  final String? dueAt;
}

class PlatformDashboardAttentionGroupEntity {
  const PlatformDashboardAttentionGroupEntity({
    required this.count,
    required this.items,
  });

  final int count;
  final List<PlatformDashboardAttentionItemEntity> items;
}

class PlatformRecentActivityEntity {
  const PlatformRecentActivityEntity({
    required this.id,
    required this.title,
    required this.module,
    required this.entityType,
    required this.actorName,
    required this.occurredAt,
    required this.source,
    this.entityId,
  });

  final int id;
  final String title;
  final String module;
  final String entityType;
  final int? entityId;
  final String? actorName;
  final String? occurredAt;
  final String source;
}

class PlatformDashboardOverviewEntity {
  const PlatformDashboardOverviewEntity({
    required this.generatedAt,
    required this.timezone,
    required this.period,
    required this.metrics,
    required this.charts,
    required this.attention,
    required this.recentActivity,
  });

  final String generatedAt;
  final String timezone;
  final PlatformDashboardPeriodEntity period;
  final PlatformDashboardMetricsEntity metrics;
  final PlatformDashboardChartsEntity charts;
  final Map<String, PlatformDashboardAttentionGroupEntity> attention;
  final List<PlatformRecentActivityEntity> recentActivity;
}