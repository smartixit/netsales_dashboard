import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/enums/billing_status.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_elevation.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_record_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';
import 'package:netsales_dashboard/widgets/buttons/custom_button.dart';
import 'package:netsales_dashboard/widgets/feedback/custom_state_view.dart';
import 'package:netsales_dashboard/widgets/feedback/custom_state_view.dart' show CustomStateSkeleton, CustomStateSkeletonLayout;
import 'package:netsales_dashboard/widgets/forui/forui.dart';

class PlatformNetworkFinancialRecordsSection extends StatelessWidget {
  const PlatformNetworkFinancialRecordsSection({
    required this.controller,
    super.key,
  });

  final PlatformNetworkCommercialController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        controller.financialRecords,
        controller.financialRecordType,
        controller.financialRecordsNextCursor,
        controller.isLoadingFinancialRecords,
        controller.isLoadingMoreFinancialRecords,
        controller.financialRecordsError,
      ]),
      builder: (context, _) {
        final colors = context.colors;
        final records = controller.financialRecords;
        final isLoading = controller.isLoadingFinancialRecords.value;
        final error = controller.financialRecordsError.value;
        final type = controller.financialRecordType.value;

        return Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadius.xlRadius,
            border: Border.all(color: colors.outlineVariant),
            boxShadow: AppElevation.level1(context),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: colors.primary.withValues(alpha: 0.10),
                            borderRadius: AppRadius.lgRadius,
                          ),
                          child: Icon(
                            Icons.account_balance_wallet_outlined,
                            color: colors.primary,
                            size: 19,
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'السجل المالي',
                                style: AppTypography.titleMedium.copyWith(
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'الفواتير والتحصيلات والاستردادات الصادرة عن Billing',
                                style: AppTypography.caption.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        CustomButton.icon(
                          icon: Icons.refresh_rounded,
                          tooltip: 'تحديث السجل المالي',
                          size: AppButtonSize.small,
                          onPressed: isLoading
                              ? null
                              : controller.refreshFinancialRecords,
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.md),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _RecordTypeTab(
                            label: 'الفواتير',
                            icon: Icons.receipt_long_outlined,
                            selected: type == PlatformBillingRecordType.invoices,
                            onPressed: () => controller.selectFinancialRecordType(
                              PlatformBillingRecordType.invoices,
                            ),
                          ),
                          SizedBox(width: AppSpacing.xs),
                          _RecordTypeTab(
                            label: 'التحصيلات',
                            icon: Icons.payments_outlined,
                            selected: type == PlatformBillingRecordType.payments,
                            onPressed: () => controller.selectFinancialRecordType(
                              PlatformBillingRecordType.payments,
                            ),
                          ),
                          SizedBox(width: AppSpacing.xs),
                          _RecordTypeTab(
                            label: 'الاستردادات',
                            icon: Icons.currency_exchange_rounded,
                            selected: type == PlatformBillingRecordType.refunds,
                            onPressed: () => controller.selectFinancialRecordType(
                              PlatformBillingRecordType.refunds,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              if (isLoading && records.isEmpty)
                Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: const CustomStateView.loading(
                    title: 'جارٍ تحميل السجل المالي…',
                    subtitle: 'نسترجع السجلات مع الحفاظ على ترقيم الخادم.',
                    presentation: CustomStatePresentation.skeletonOnly,
                    showLoadingSkeleton: true,
                    skeleton: CustomStateSkeleton(
                      layout: CustomStateSkeletonLayout.list,
                      itemCount: 4,
                      cardHeight: 76,
                      hasLeading: true,
                      hasTrailing: true,
                    ),
                  ),
                )
              else if (error != null && records.isEmpty)
                Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: CustomStateView.error(
                    title: 'تعذر تحميل السجل المالي',
                    subtitle: error,
                    onAction: controller.refreshFinancialRecords,
                  ),
                )
              else if (records.isEmpty)
                Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: CustomStateView.empty(
                    title: _emptyTitle(type),
                    subtitle: _emptySubtitle(type),
                    presentation: CustomStatePresentation.compact,
                    icon: Icons.receipt_long_outlined,
                  ),
                )
              else ...[
                if (error != null)
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      0,
                    ),
                    child: ForuiAlert(
                      variant: ForuiAlertVariant.destructive,
                      title: const Text('تعذر تحديث السجل المالي'),
                      subtitle: Text(error),
                    ),
                  ),
                for (var index = 0; index < records.length; index++) ...[
                  _FinancialRecordTile(record: records[index]),
                  if (index != records.length - 1)
                    Divider(
                      height: 1,
                      indent: AppSpacing.lg,
                      endIndent: AppSpacing.lg,
                      color: colors.outlineVariant.withValues(alpha: 0.70),
                    ),
                ],
                if (controller.financialRecordsNextCursor.value != null)
                  Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: ForuiButton(
                      variant: ForuiButtonVariant.outline,
                      onPress: controller.isLoadingMoreFinancialRecords.value
                          ? null
                          : controller.loadMoreFinancialRecords,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (controller.isLoadingMoreFinancialRecords.value)
                            const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            const Icon(Icons.expand_more_rounded, size: 18),
                          SizedBox(width: AppSpacing.xs),
                          Text(
                            controller.isLoadingMoreFinancialRecords.value
                                ? 'جارٍ تحميل المزيد…'
                                : 'تحميل سجلات أقدم',
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  String _emptyTitle(PlatformBillingRecordType type) => switch (type) {
    PlatformBillingRecordType.invoices => 'لا توجد فواتير لهذه الشبكة',
    PlatformBillingRecordType.payments => 'لا توجد تحصيلات مسجلة',
    PlatformBillingRecordType.refunds => 'لا توجد استردادات مسجلة',
  };

  String _emptySubtitle(PlatformBillingRecordType type) => switch (type) {
    PlatformBillingRecordType.invoices =>
      'ستظهر هنا فواتير الشبكة الصادرة من محرك Billing.',
    PlatformBillingRecordType.payments =>
      'ستظهر هنا مبالغ التحصيل وحالات مراجعتها واعتمادها.',
    PlatformBillingRecordType.refunds =>
      'ستظهر هنا الاستردادات المرتبطة بالتحصيلات والإشعارات الدائنة.',
  };
}

class _RecordTypeTab extends StatelessWidget {
  const _RecordTypeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ForuiButton(
      size: .sm,
      variant: selected ? ForuiButtonVariant.primary : ForuiButtonVariant.outline,
      onPress: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15),
          SizedBox(width: AppSpacing.xs),
          Text(label),
        ],
      ),
    );
  }
}

class _FinancialRecordTile extends StatelessWidget {
  const _FinancialRecordTile({required this.record});

  final PlatformBillingRecordEntity record;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final presentation = EnumPresentationRegistry.resolveBillingStatus(
      BillingStatus.fromWire(record.status),
      serverLabel: record.statusLabel,
    );
    final typeIcon = switch (record.type) {
      PlatformBillingRecordType.invoices => Icons.receipt_long_outlined,
      PlatformBillingRecordType.payments => Icons.payments_outlined,
      PlatformBillingRecordType.refunds => Icons.currency_exchange_rounded,
    };
    final typeLabel = switch (record.type) {
      PlatformBillingRecordType.invoices => 'فاتورة',
      PlatformBillingRecordType.payments => 'تحصيل',
      PlatformBillingRecordType.refunds => 'استرداد',
    };

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHigh,
              borderRadius: AppRadius.lgRadius,
            ),
            alignment: Alignment.center,
            child: Icon(typeIcon, size: 19, color: colors.primary),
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
                        record.reference,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelLarge.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    CustomStatusBadge.fromPresentation(
                      presentation,
                      isCompact: true,
                      showDot: true,
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  [
                    typeLabel,
                    if (record.relatedReference?.isNotEmpty == true)
                      record.relatedReference!,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (record.summary?.isNotEmpty == true) ...[
                  SizedBox(height: AppSpacing.xxs),
                  Text(
                    record.summary!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                record.amount,
                style: AppTypography.titleSmall.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                record.currencyCode,
                style: AppTypography.caption.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (record.occurredAt != null)
                Text(
                  record.occurredAt!,
                  style: AppTypography.caption.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
