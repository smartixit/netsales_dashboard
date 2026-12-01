import 'dart:ui' show FontFeature;

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_section_container.dart';

class PlatformDashboardDistributionSection extends StatelessWidget {
  const PlatformDashboardDistributionSection({
    super.key,
    required this.distribution,
  });

  final List<PlatformProviderDistributionEntity> distribution;

  @override
  Widget build(BuildContext context) {
    if (distribution.isEmpty) return const SizedBox.shrink();

    final grouped = <String, List<PlatformProviderDistributionEntity>>{};
    for (final item in distribution) {
      grouped.putIfAbsent(item.entity, () => []).add(item);
    }

    final theme = context.theme;
    return PlatformDashboardSectionContainer(
      title: 'توزيع حالات الكيانات',
      subtitle: 'الأعداد التي أعادها الخادم بحسب الحالة',
      children: [
        for (final entry in grouped.entries) ...[
          if (entry.key != grouped.keys.first)
            const SizedBox(height: 14),
          Text(
            _entityLabel(entry.key),
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 9),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: entry.value.map((item) {
              return Container(
                padding: const EdgeInsetsDirectional.fromSTEB(11, 7, 11, 7),
                decoration: BoxDecoration(
                  color: theme.colors.muted,
                  borderRadius: theme.style.borderRadius.md,
                  border: Border.all(
                    color: theme.colors.border.withValues(alpha: 0.72),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.statusLabel,
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Text(
                      item.value.toString(),
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.foreground,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(growable: false),
          ),
        ],
      ],
    );
  }

  String _entityLabel(String entity) => switch (entity) {
    'network' || 'networks' => 'الشبكات',
    'pos' || 'point_of_sale' => 'نقاط البيع',
    _ => entity,
  };
}
