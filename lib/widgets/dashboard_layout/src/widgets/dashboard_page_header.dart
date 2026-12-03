import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

@immutable
class DashboardPageHeaderData {
  const DashboardPageHeaderData({
    required this.title,
    this.description,
    this.icon,
    this.actions = const [],
    this.compact = false,
  });

  final String title;
  final String? description;
  final IconData? icon;
  final List<Widget> actions;
  final bool compact;
}

class DashboardPageHeader extends StatelessWidget {
  const DashboardPageHeader({required this.data, super.key});

  final DashboardPageHeaderData data;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = data.compact;
        final narrow = constraints.maxWidth < 680;
        final title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              data.title,
              maxLines: compact ? 1 : 2,
              overflow: TextOverflow.ellipsis,
              style: (compact
                      ? theme.typography.body.md
                      : theme.typography.display.xl)
                  .copyWith(
                    color: theme.colors.foreground,
                    fontSize: compact ? 22 : null,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            if (data.description != null) ...[
              const SizedBox(height: 4),
              Text(
                data.description!,
                maxLines: compact ? 2 : 3,
                overflow: TextOverflow.ellipsis,
                style: (compact
                        ? theme.typography.body.xs
                        : theme.typography.body.sm)
                    .copyWith(color: theme.colors.mutedForeground),
              ),
            ],
          ],
        );

        final identity = Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (data.icon != null) ...[
              Container(
                width: compact ? 38 : 44,
                height: compact ? 38 : 44,
                decoration: BoxDecoration(
                  color: theme.colors.secondary,
                  borderRadius: BorderRadius.circular(compact ? 11 : 12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  data.icon,
                  size: compact ? 18 : 20,
                  color: theme.colors.secondaryForeground,
                ),
              ),
              SizedBox(width: compact ? 11 : 14),
            ],
            Expanded(child: title),
          ],
        );

        final content = narrow && data.actions.isNotEmpty
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  identity,
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: data.actions),
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: identity),
                  if (data.actions.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    Flexible(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.end,
                          children: data.actions,
                        ),
                      ),
                    ),
                  ],
                ],
              );

        if (!compact) return content;

        return Container(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
          decoration: BoxDecoration(
            border: Border.all(color: theme.colors.border),
            borderRadius: BorderRadius.circular(16),
          ),
          child: content,
        );
      },
    );
  }
}
