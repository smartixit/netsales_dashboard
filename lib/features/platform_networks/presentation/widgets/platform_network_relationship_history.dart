import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_callbacks.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_view_data.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_history_list.dart';

class PlatformNetworkRelationshipHistory extends StatelessWidget {
  const PlatformNetworkRelationshipHistory({
    required this.data,
    required this.callbacks,
    required this.relationshipName,
    super.key,
  });

  final PlatformNetworkDirectoryViewData data;
  final PlatformNetworkDirectoryCallbacks callbacks;
  final String relationshipName;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ForuiCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: colors.skyAccent.withValues(alpha: 0.10),
                    borderRadius: AppRadius.mdRadius,
                    border: Border.all(
                      color: colors.skyAccent.withValues(alpha: 0.20),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.history_rounded,
                    size: 19,
                    color: colors.skyAccent,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'سجل العلاقة التشغيلية',
                        style: AppTypography.headlineSmall.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      Text(
                        relationshipName,
                        style: AppTypography.bodySmall.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerLow,
                    borderRadius: AppRadius.fullRadius,
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Text(
                    'مصدر السجل: الخادم',
                    style: AppTypography.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            if (data.detailErrorMessage != null) ...[
              SizedBox(height: AppSpacing.md),
              ForuiAlert(
                variant: ForuiAlertVariant.destructive,
                title: const Text('تعذر تحميل سجل العلاقة'),
                subtitle: Text(data.detailErrorMessage!),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: ForuiButton(
                  variant: ForuiButtonVariant.outline,
                  size: .sm,
                  onPress: data.isLoadingAgreements || data.isLoadingEvents
                      ? null
                      : data.selectedHistoryTabIndex == 0
                          ? callbacks.onRetryAgreements
                          : callbacks.onRetryEvents,
                  child: const Text('إعادة تحميل السجل'),
                ),
              ),
            ],
            SizedBox(height: AppSpacing.lg),
            ForuiTabs(
              key: ValueKey(data.selectedHistoryTabIndex),
              control: ForuiTabControl.managed(
                initial: data.selectedHistoryTabIndex,
                onChange: callbacks.onHistoryTabChanged,
              ),
              children: [
                ForuiTabEntry(
                  label: const Text('الاتفاقيات'),
                  child: PlatformNetworkHistoryList(
                    items: data.agreementHistoryItems,
                    isLoading: data.isLoadingAgreements,
                    isPermitted: data.canViewAgreements,
                    nextCursor: data.agreementsNextCursor,
                    onLoadMore: callbacks.onLoadMoreAgreements,
                  ),
                ),
                ForuiTabEntry(
                  label: const Text('الأحداث'),
                  child: PlatformNetworkHistoryList(
                    items: data.eventHistoryItems,
                    isLoading: data.isLoadingEvents,
                    isPermitted: data.canViewEvents,
                    nextCursor: data.eventsNextCursor,
                    onLoadMore: callbacks.onLoadMoreEvents,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
