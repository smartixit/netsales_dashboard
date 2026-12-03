import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_dashboard/domain/entities/platform_dashboard_overview_entity.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/formatters/platform_dashboard_date_formatter.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/models/platform_dashboard_period_option.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/widgets/indicators/custom_segmented_bar.dart';

class PlatformDashboardControlBar extends StatelessWidget {
  const PlatformDashboardControlBar({
    super.key,
    required this.periodOptions,
    required this.selectedPeriod,
    required this.generatedAt,
    required this.periodStart,
    required this.periodEnd,
    required this.isRefreshing,
    required this.onPeriodChanged,
    required this.onRefresh,
  });

  final List<PlatformDashboardPeriodOption> periodOptions;
  final PlatformDashboardPeriod selectedPeriod;
  final String generatedAt;
  final String periodStart;
  final String periodEnd;
  final bool isRefreshing;
  final ValueChanged<PlatformDashboardPeriod> onPeriodChanged;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final selectedIndex = periodOptions.indexWhere(
      (option) => option.period == selectedPeriod,
    );
    final reportHeading = Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: colors.primary.withValues(alpha: 0.12),
            ),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.date_range_rounded,
            size: 19,
            color: colors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'نطاق التقرير',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'اختر الفترة التي تريد مراجعة أداء المنصة خلالها',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppTypography.caption.fontSize,
                  height: 1.3,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final refreshButton = ForuiButton(
      variant: ForuiButtonVariant.outline,
      onPress: isRefreshing ? null : onRefresh,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.refresh_rounded,
            size: 15,
            color: colors.primary,
          ),
          const SizedBox(width: 8),
          Text(isRefreshing ? 'جارٍ التحديث' : 'تحديث البيانات'),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 17, 20, 15),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.72),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.045),
            blurRadius: 22,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 580) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    reportHeading,
                    const SizedBox(height: 12),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: refreshButton,
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: reportHeading),
                  const SizedBox(width: 12),
                  refreshButton,
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          CustomSegmentedBar(
            selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
            onSegmentChanged: (index) {
              if (index < periodOptions.length) {
                onPeriodChanged(periodOptions[index].period);
              }
            },
            compact: true,
            items: [
              for (final option in periodOptions)
                CustomSegmentItem(label: option.label),
            ],
          ),
          const SizedBox(height: 13),
          Container(
            height: 1,
            color: colors.outlineVariant.withValues(alpha: 0.52),
          ),
          const SizedBox(height: 11),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 13,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'من ${PlatformDashboardDateFormatter.format(periodStart)}'
                    '  —  '
                    '${PlatformDashboardDateFormatter.format(periodEnd)}',
                    style: TextStyle(
                      fontSize: AppTypography.caption.fontSize,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 13,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'آخر تحديث: ${PlatformDashboardDateFormatter.format(generatedAt)}',
                    style: TextStyle(
                      fontSize: AppTypography.caption.fontSize,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
