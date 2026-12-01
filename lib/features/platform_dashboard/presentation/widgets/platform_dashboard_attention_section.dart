import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:forui_lucide/forui_lucide.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/formatters/platform_dashboard_date_formatter.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_attention_view_data.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/widgets/platform_dashboard_section_container.dart';

class PlatformDashboardAttentionSection extends StatelessWidget {
  const PlatformDashboardAttentionSection({
    super.key,
    required this.groups,
  });

  final List<PlatformDashboardAttentionViewData> groups;

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) return const SizedBox.shrink();

    final activeGroups = groups
        .where((group) => group.count > 0 || group.items.isNotEmpty)
        .toList(growable: false);
    final theme = context.theme;

    return PlatformDashboardSectionContainer(
      title: 'يتطلب المتابعة',
      children: activeGroups.isEmpty
          ? [
              Text(
                'لا توجد عناصر تتطلب المتابعة حاليًا.',
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ]
          : activeGroups.map((group) {
        final items = group.items.take(3).toList(growable: false);
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(group.label)),
                  Text(
                    group.count.toString(),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              if (items.isNotEmpty) ...[
                const SizedBox(height: 7),
                ...items.map(
                  (item) => Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 12,
                      top: 5,
                    ),
                    child: Row(
                      children: [
                        const Icon(FLucideIcons.circleDot, size: 13),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                item.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        if (item.dueAt != null || item.occurredAt != null)
                          Text(
                            PlatformDashboardDateFormatter.format(
                              item.dueAt ?? item.occurredAt,
                            ),
                            style: const TextStyle(fontSize: 10),
                          ),
                      ],
                    ),
                  ),
                ),
                if (group.count > items.length)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 21, top: 5),
                    child: Text(
                      'المعروض ${items.length} من أصل ${group.count}',
                      style: TextStyle(
                        fontSize: 10,
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ),
              ],
            ],
          ),
        );
      }).toList(growable: false),
    );
  }
}
