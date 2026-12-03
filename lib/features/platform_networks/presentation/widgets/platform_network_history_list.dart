import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_history_item_view_data.dart';

class PlatformNetworkHistoryList extends StatelessWidget {
  const PlatformNetworkHistoryList({
    required this.items,
    required this.isLoading,
    required this.isPermitted,
    required this.nextCursor,
    required this.onLoadMore,
    super.key,
  });

  final List<PlatformNetworkHistoryItemViewData> items;
  final bool isLoading;
  final bool isPermitted;
  final String? nextCursor;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (!isPermitted) {
      return const ForuiAlert(
        title: Text('الوصول غير متاح'),
        subtitle: Text('يتطلب عرض هذا السجل صلاحية مستقلة على مستوى المنصة.'),
      );
    }

    if (isLoading && items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(28),
        child: Center(child: ForuiCircularProgress()),
      );
    }

    if (items.isEmpty) {
      return Container(
        padding: EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: AppRadius.lgRadius,
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          children: [
            Icon(
              Icons.history_toggle_off_rounded,
              size: 28,
              color: colors.onSurfaceVariant,
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              'لا توجد عناصر في هذا السجل',
              style: AppTypography.titleSmall.copyWith(
                color: colors.onSurface,
              ),
            ),
            SizedBox(height: AppSpacing.xxs),
            Text(
              'لم يُرجع الخادم سجلات إضافية لهذه العلاقة.',
              style: AppTypography.bodySmall.copyWith(
                color: colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.primary.withValues(alpha: 0.20),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        index == 0
                            ? Icons.fiber_manual_record_rounded
                            : Icons.circle_outlined,
                        size: 11,
                        color: colors.primary,
                      ),
                    ),
                    if (index != items.length - 1)
                      Container(
                        width: 1,
                        height: 42,
                        color: colors.outlineVariant,
                      ),
                  ],
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: AppRadius.mdRadius,
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.title,
                          style: AppTypography.titleSmall.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                        SizedBox(height: AppSpacing.xxs),
                        Text(
                          item.subtitle,
                          style: AppTypography.bodySmall.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        SizedBox(height: AppSpacing.xs),
                        Text(
                          item.details,
                          style: AppTypography.caption.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        if (nextCursor != null)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ForuiButton(
              variant: ForuiButtonVariant.outline,
              size: .sm,
              onPress: isLoading ? null : onLoadMore,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isLoading)
                    const SizedBox.square(
                      dimension: 13,
                      child: ForuiCircularProgress(),
                    )
                  else
                    const Icon(Icons.expand_more_rounded, size: 16),
                  const SizedBox(width: 6),
                  const Text('تحميل المزيد من السجل'),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
