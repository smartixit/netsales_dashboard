import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_elevation.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/core/presentation/enums/semantic_tone.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';
import 'package:netsales_dashboard/widgets/images/custom_cached_image.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';

class PlatformNetworkQueuePane extends StatelessWidget {
  const PlatformNetworkQueuePane({
    required this.networks,
    required this.selectedNetworkId,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.isLoading,
    required this.errorMessage,
    required this.nextCursor,
    required this.previousCursor,
    required this.onSelectNetwork,
    required this.onRefresh,
    required this.onNextPage,
    required this.onPreviousPage,
    super.key,
  });

  final List<PlatformNetworkReviewEntity> networks;
  final int? selectedNetworkId;
  final String searchQuery;
  final ValueChanged<TextEditingValue> onSearchChanged;
  final bool isLoading;
  final String? errorMessage;
  final String? nextCursor;
  final String? previousCursor;
  final ValueChanged<int> onSelectNetwork;
  final VoidCallback onRefresh;
  final VoidCallback onNextPage;
  final VoidCallback onPreviousPage;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.xlRadius,
        border: Border.all(color: colors.outlineVariant),
        boxShadow: AppElevation.level2(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.10),
                    borderRadius: AppRadius.mdRadius,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.inbox_outlined,
                    size: 18,
                    color: colors.primary,
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'قائمة الانتظار',
                        style: AppTypography.titleMedium.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      Text(
                        'مرتبة وفق استجابة الخادم',
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                ForuiButton(
                  variant: ForuiButtonVariant.ghost,
                  size: .sm,
                  onPress: isLoading ? null : onRefresh,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.refresh_rounded, size: 15),
                      SizedBox(width: 4),
                      Text('تحديث'),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: ForuiTextFormField(
                    control: ForuiTextFieldControl.lifted(
                      value: TextEditingValue(
                        text: searchQuery,
                        selection: TextSelection.collapsed(
                          offset: searchQuery.length,
                        ),
                      ),
                      onChange: onSearchChanged,
                    ),
                    label: const Text('البحث في الطلبات'),
                    hint: 'اسم الشبكة أو المالك أو الاتصال',
                  ),
                ),
                if (searchQuery.isNotEmpty) ...[
                  SizedBox(width: AppSpacing.xs),
                  ForuiButton(
                    variant: ForuiButtonVariant.ghost,
                    onPress: () => onSearchChanged(const TextEditingValue()),
                    child: const Icon(Icons.close_rounded, size: 17),
                  ),
                ],
              ],
            ),
            if (errorMessage != null) ...[
              SizedBox(height: AppSpacing.sm),
              ForuiAlert(
                variant: ForuiAlertVariant.destructive,
                title: const Text('تعذر تحميل قائمة الانتظار'),
                subtitle: Text(errorMessage!),
              ),
            ],
            SizedBox(height: AppSpacing.md),
            Expanded(child: _QueueBody(
              networks: networks,
              selectedNetworkId: selectedNetworkId,
              isLoading: isLoading,
              onSelectNetwork: onSelectNetwork,
            )),
            SizedBox(height: AppSpacing.md),
            Divider(height: 1, color: colors.outlineVariant),
            SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                ForuiButton(
                  variant: ForuiButtonVariant.outline,
                  size: .sm,
                  onPress: previousCursor == null || isLoading
                      ? null
                      : onPreviousPage,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chevron_right_rounded, size: 16),
                      SizedBox(width: 3),
                      Text('السابق'),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  'صفحات Cursor',
                  style: AppTypography.caption.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                ForuiButton(
                  variant: ForuiButtonVariant.outline,
                  size: .sm,
                  onPress: nextCursor == null || isLoading ? null : onNextPage,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('التالي'),
                      SizedBox(width: 3),
                      Icon(Icons.chevron_left_rounded, size: 16),
                    ],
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

class _QueueBody extends StatelessWidget {
  const _QueueBody({
    required this.networks,
    required this.selectedNetworkId,
    required this.isLoading,
    required this.onSelectNetwork,
  });

  final List<PlatformNetworkReviewEntity> networks;
  final int? selectedNetworkId;
  final bool isLoading;
  final ValueChanged<int> onSelectNetwork;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (isLoading && networks.isEmpty) {
      return const Center(child: ForuiCircularProgress());
    }
    if (networks.isEmpty) {
      return Center(
        child: Container(
          padding: EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: AppRadius.lgRadius,
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.mark_email_read_outlined,
                size: 32,
                color: colors.primary,
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                'قائمة الانتظار خالية',
                style: AppTypography.titleMedium.copyWith(
                  color: colors.onSurface,
                ),
              ),
              SizedBox(height: AppSpacing.xs),
              Text(
                'لا توجد طلبات شبكات معلقة تطابق البحث الحالي.',
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsetsDirectional.only(end: AppSpacing.xs),
      itemCount: networks.length,
      separatorBuilder: (_, _) => SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final network = networks[index];
        return _QueueNetworkTile(
          network: network,
          selected: network.id == selectedNetworkId,
          onTap: () => onSelectNetwork(network.id),
        );
      },
    );
  }
}

class _QueueNetworkTile extends StatelessWidget {
  const _QueueNetworkTile({
    required this.network,
    required this.selected,
    required this.onTap,
  });

  final PlatformNetworkReviewEntity network;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: selected
          ? colors.primary.withValues(alpha: 0.08)
          : colors.surfaceContainerLow,
      borderRadius: AppRadius.lgRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgRadius,
        child: Container(
          padding: EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgRadius,
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: CustomCachedImage.logo(
                  url: network.logoUrl,
                  size: 46,
                  fallbackText: network.name.isEmpty
                      ? 'N'
                      : network.name.substring(0, 1),
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            network.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.titleSmall.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                        CustomStatusBadge(
                          label: network.statusLabel,
                          tone: SemanticTone.primary,
                          showDot: true,
                          isCompact: true,
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.xxs),
                    Text(
                      network.holderName ?? 'مالك الشبكة غير محدد',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: colors.onSurfaceVariant,
                        ),
                        SizedBox(width: AppSpacing.xxs),
                        Expanded(
                          child: Text(
                            network.locationLabel.isEmpty
                                ? 'الموقع غير محدد'
                                : network.locationLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Text(
                      network.createdAt ?? 'تاريخ الطلب غير متاح',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.chevron_left_rounded,
                size: 18,
                color: selected ? colors.primary : colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
