import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/formatters/platform_dashboard_date_formatter.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_attention_view_data.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';

class PlatformDashboardAttentionSection extends StatelessWidget {
  const PlatformDashboardAttentionSection({
    super.key,
    required this.groups,
    required this.canReviewNetworks,
    required this.onOpenNetworkReview,
  });

  final List<PlatformDashboardAttentionViewData> groups;
  final bool canReviewNetworks;
  final VoidCallback onOpenNetworkReview;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final activeGroups = groups
        .where((group) => group.count > 0 || group.items.isNotEmpty)
        .toList(growable: false);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.68),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  FLucideIcons.clipboardCheck,
                  size: 18,
                  color: colors.warning,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مركز المتابعة',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'العناصر التي تستدعي انتباه فريق إدارة المنصة',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: AppTypography.caption.fontSize,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: activeGroups.isEmpty
                      ? colors.success.withValues(alpha: 0.09)
                      : colors.warning.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  activeGroups.isEmpty
                      ? 'لا توجد متابعة'
                      : '${activeGroups.length} فئات',
                  style: TextStyle(
                    color: activeGroups.isEmpty
                        ? colors.success
                        : colors.warning,
                    fontSize: AppTypography.caption.fontSize,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          if (activeGroups.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 17,
              ),
              decoration: BoxDecoration(
                color: colors.success.withValues(alpha: 0.055),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colors.success.withValues(alpha: 0.16),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    FLucideIcons.shieldCheck,
                    color: colors.success,
                    size: 19,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'لا توجد عناصر تتطلب تدخلاً في الوقت الحالي.',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 1120
                    ? 4
                    : constraints.maxWidth >= 700
                        ? 2
                        : 1;
                const spacing = 12.0;
                final itemWidth =
                    (constraints.maxWidth - (spacing * (columns - 1))) /
                    columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final group in activeGroups)
                      SizedBox(
                        width: itemWidth,
                        child: _AttentionCard(
                          group: group,
                          canReviewNetworks: canReviewNetworks,
                          onOpenNetworkReview: onOpenNetworkReview,
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _AttentionCard extends StatelessWidget {
  const _AttentionCard({
    required this.group,
    required this.canReviewNetworks,
    required this.onOpenNetworkReview,
  });

  final PlatformDashboardAttentionViewData group;
  final bool canReviewNetworks;
  final VoidCallback onOpenNetworkReview;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isNetworkReview = group.key == 'pending_networks';
    final isExpiring = group.key == 'expiring_subscriptions';
    final accent = isExpiring ? colors.info : colors.warning;
    final icon = isNetworkReview
        ? FLucideIcons.clipboardCheck
        : isExpiring
            ? FLucideIcons.clock
            : FLucideIcons.circleDot;
    final firstItem = group.items.isEmpty ? null : group.items.first;
    final firstItemDate = firstItem?.dueAt ?? firstItem?.occurredAt;

    return Container(
      constraints: const BoxConstraints(minHeight: 142),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.72),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(11),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 17, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  group.label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                group.count.toString(),
                style: TextStyle(
                  color: accent,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
            ],
          ),
          if (firstItem != null) ...[
            const SizedBox(height: 13),
            Container(
              height: 1,
              color: colors.outlineVariant.withValues(alpha: 0.52),
            ),
            const SizedBox(height: 10),
            Text(
              firstItem.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: AppTypography.caption.fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              firstItem.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: AppTypography.caption.fontSize,
              ),
            ),
          ] else ...[
            const SizedBox(height: 9),
            Text(
              'عدد العناصر المسجلة ضمن هذه الفئة',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: AppTypography.caption.fontSize,
                height: 1.4,
              ),
            ),
          ],
          if (firstItemDate != null) ...[
            const SizedBox(height: 8),
            Text(
              PlatformDashboardDateFormatter.format(firstItemDate),
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: AppTypography.caption.fontSize,
              ),
            ),
          ],
          if (isNetworkReview && canReviewNetworks) ...[
            const SizedBox(height: 11),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ForuiButton(
                variant: ForuiButtonVariant.outline,
                onPress: onOpenNetworkReview,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('فتح قائمة المراجعة'),
                    const SizedBox(width: 6),
                    Icon(
                      FLucideIcons.arrowUpLeft,
                      size: 13,
                      color: colors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
