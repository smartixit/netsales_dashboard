import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/widgets/cards/custom_kpi_card_data.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';

/// Forui-backed KPI tile used by [CustomStatusSummaryStrip].
class CustomKpiSummaryCard extends StatelessWidget {
  const CustomKpiSummaryCard({
    super.key,
    required this.data,
    this.isLoading = false,
    this.isSelected = false,
    this.onTap,
  });

  final CustomKpiCardData data;
  final bool isLoading;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ForuiCard(
      child: ForuiButton(
        onPress: onTap,
        variant: isSelected ? FButtonVariant.primary : FButtonVariant.outline,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 132),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(data.icon, color: data.color),
                    AppSpacing.hXs,
                    Flexible(
                      child: Text(
                        data.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSmall,
                      ),
                    ),
                  ],
                ),
                AppSpacing.vXs,
                Text(
                  isLoading ? '—' : data.value,
                  style: AppTypography.titleMedium,
                ),
                if (data.description case final description?) ...[
                  AppSpacing.vXs,
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
