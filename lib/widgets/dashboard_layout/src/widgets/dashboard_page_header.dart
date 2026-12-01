import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

@immutable
class DashboardPageHeaderData {
  const DashboardPageHeaderData({
    required this.title,
    this.description,
    this.icon,
    this.actions = const [],
  });

  final String title;
  final String? description;
  final IconData? icon;
  final List<Widget> actions;
}

class DashboardPageHeader extends StatelessWidget {
  const DashboardPageHeader({required this.data, super.key});

  final DashboardPageHeaderData data;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (data.icon != null) ...[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: theme.colors.secondary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(data.icon, color: theme.colors.secondaryForeground),
          ),
          const SizedBox(width: 14),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.title,
                style: theme.typography.display.xl.copyWith(
                  color: theme.colors.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (data.description != null) ...[
                const SizedBox(height: 4),
                Text(
                  data.description!,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (data.actions.isNotEmpty)
          Wrap(spacing: 8, runSpacing: 8, children: data.actions),
      ],
    );
  }
}
