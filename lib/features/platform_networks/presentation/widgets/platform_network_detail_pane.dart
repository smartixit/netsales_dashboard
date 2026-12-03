import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_elevation.dart';
import 'package:netsales_dashboard/core/themes/app_gradients.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/widgets/feedback/custom_state_view.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';
import 'package:netsales_dashboard/widgets/images/custom_cached_image.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_commercial_tab.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_decision_tab.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_profile_tab.dart';

class PlatformNetworkDetailPane extends StatelessWidget {
  const PlatformNetworkDetailPane({
    required this.network,
    required this.isLoading,
    required this.isProcessing,
    required this.canApprove,
    required this.canReject,
    required this.canViewBilling,
    required this.commercialController,
    required this.onCreateSubscriptionRequested,
    required this.onApproveTrialRequested,
    required this.errorMessage,
    required this.operationMessage,
    required this.onApprove,
    required this.onReject,
    super.key,
  });

  final PlatformNetworkReviewEntity? network;
  final bool isLoading;
  final bool isProcessing;
  final bool canApprove;
  final bool canReject;
  final bool canViewBilling;
  final PlatformNetworkCommercialController commercialController;
  final VoidCallback onCreateSubscriptionRequested;
  final ValueChanged<int> onApproveTrialRequested;
  final String? errorMessage;
  final String? operationMessage;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final statusPresentation = network == null
        ? null
        : EnumPresentationRegistry.resolveNetworkStatus(
            network!.status,
            serverLabel: network!.statusLabel,
          );

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.xlRadius,
        border: Border.all(color: colors.outlineVariant),
        boxShadow: AppElevation.level2(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (network != null && statusPresentation != null)
              _ReviewNetworkIdentity(
                network: network!,
                statusPresentation: statusPresentation,
              )
            else
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.10),
                      borderRadius: AppRadius.mdRadius,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.fact_check_outlined,
                      color: colors.primary,
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'ملف قرار الشبكة',
                      style: AppTypography.headlineSmall.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            if (errorMessage != null) ...[
              SizedBox(height: AppSpacing.md),
              ForuiAlert(
                variant: ForuiAlertVariant.destructive,
                title: const Text('تعذر تنفيذ العملية'),
                subtitle: Text(errorMessage!),
              ),
            ],
            if (operationMessage != null) ...[
              SizedBox(height: AppSpacing.md),
              ForuiAlert(
                title: const Text('تم تسجيل القرار'),
                subtitle: Text(operationMessage!),
              ),
            ],
            if (isLoading && network == null)
              const Expanded(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CustomStateView.loading(
                    title: 'جارٍ تحميل ملف الشبكة',
                    subtitle: 'نحمّل بيانات التسجيل والتفاصيل اللازمة للمراجعة.',
                    presentation: CustomStatePresentation.skeletonOnly,
                    skeleton: CustomStateSkeleton(
                      layout: CustomStateSkeletonLayout.list,
                      itemCount: 5,
                      cardHeight: 72,
                      hasLeading: true,
                      hasTrailing: true,
                    ),
                  ),
                ),
              )
            else if (network == null)
              const Expanded(
                child: Center(
                  child: CustomStateView.empty(
                    title: 'لم يتم اختيار شبكة',
                    subtitle: 'اختر طلباً من قائمة المراجعة لعرض ملفه واتخاذ القرار المناسب.',
                  ),
                ),
              )
            else ...[
              SizedBox(height: AppSpacing.md),
              Expanded(
                child: ForuiTabs(
                  scrollable: true,
                  children: [
                    ForuiTabEntry(
                      label: const Text('ملف التسجيل'),
                      child: PlatformNetworkProfileTab(network: network!),
                    ),
                    ForuiTabEntry(
                      label: const Text('سجل القرار'),
                      child: PlatformNetworkDecisionTab(network: network!),
                    ),
                    if (canViewBilling && network!.status == NetworkStatus.active)
                      ForuiTabEntry(
                        label: const Text('الوضع التجاري'),
                        child: PlatformNetworkCommercialTab(
                          controller: commercialController,
                          onCreateSubscriptionRequested:
                              onCreateSubscriptionRequested,
                          onApproveTrialRequested: onApproveTrialRequested,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: AppSpacing.md),
              if (network!.status == NetworkStatus.pending &&
                  (canApprove || canReject))
                _ReviewDecisionBar(
                  isProcessing: isProcessing,
                  canApprove: canApprove,
                  canReject: canReject,
                  onApprove: onApprove,
                  onReject: onReject,
                )
              else if (network!.status == NetworkStatus.active)
                const ForuiAlert(
                  title: Text('الشبكة معتمدة ونشطة'),
                  subtitle: Text(
                    'اكتمل قرار الاعتماد. لا ينشئ الاعتماد اشتراكاً أو تجربة تلقائياً؛ تُدار الخطوة التجارية من تبويب Billing.',
                  ),
                )
              else if (network!.status == NetworkStatus.rejected)
                ForuiAlert(
                  variant: ForuiAlertVariant.destructive,
                  title: const Text('تم رفض الطلب'),
                  subtitle: Text(
                    network!.rejectionReason?.isNotEmpty == true
                        ? network!.rejectionReason!
                        : 'لا يوجد سبب رفض محفوظ في الاستجابة.',
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReviewNetworkIdentity extends StatelessWidget {
  const _ReviewNetworkIdentity({
    required this.network,
    required this.statusPresentation,
  });

  final PlatformNetworkReviewEntity network;
  final EnumPresentation statusPresentation;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: AppGradients.entityObsidian(context),
        borderRadius: AppRadius.lgRadius,
        border: Border.all(
          color: colors.executiveGoldAccent.withValues(alpha: 0.25),
        ),
        boxShadow: AppElevation.level1(context),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: CustomCachedImage.logo(
              url: network.logoUrl,
              size: 56,
              fallbackText: network.name.isEmpty
                  ? 'N'
                  : network.name.substring(0, 1),
              fallbackTextStyle: AppTypography.headlineSmall.copyWith(
                color: colors.onSurface,
              ),
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NETWORK APPLICATION',
                  style: AppTypography.caption.copyWith(
                    color: colors.executiveGoldAccent,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  network.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.headlineSmall.copyWith(
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  network.holderName ?? 'بيانات المالك غير متاحة',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.74),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.sm),
          CustomStatusBadge.fromPresentation(
            statusPresentation,
            isCompact: true,
            showDot: true,
            backgroundColor: Colors.white.withValues(alpha: 0.10),
            foregroundColor: Colors.white,
            borderColor: Colors.white.withValues(alpha: 0.24),
          ),
        ],
      ),
    );
  }
}

class _ReviewDecisionBar extends StatelessWidget {
  const _ReviewDecisionBar({
    required this.isProcessing,
    required this.canApprove,
    required this.canReject,
    required this.onApprove,
    required this.onReject,
  });

  final bool isProcessing;
  final bool canApprove;
  final bool canReject;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 430;
          final reject = ForuiButton(
            variant: ForuiButtonVariant.destructive,
            onPress: isProcessing || !canReject ? null : onReject,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.close_rounded, size: 16),
                SizedBox(width: 6),
                Text('رفض الطلب'),
              ],
            ),
          );
          final approve = ForuiButton(
            onPress: isProcessing || !canApprove ? null : onApprove,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.verified_rounded, size: 16),
                SizedBox(width: 6),
                Text('اعتماد الشبكة'),
              ],
            ),
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (canApprove) approve,
                if (canApprove && canReject) SizedBox(height: AppSpacing.sm),
                if (canReject) reject,
                if (isProcessing) ...[
                  SizedBox(height: AppSpacing.sm),
                  const CustomStateView.loading(
                    title: 'جارٍ تنفيذ القرار…',
                    presentation: CustomStatePresentation.compact,
                    showLoadingSkeleton: false,
                  ),
                ],
              ],
            );
          }

          return Row(
            children: [
              if (canReject) Expanded(child: reject),
              if (canApprove && canReject) SizedBox(width: AppSpacing.sm),
              if (canApprove) Expanded(child: approve),
              if (isProcessing) ...[
                SizedBox(width: AppSpacing.md),
                const CustomStateView.loading(
                  title: 'جارٍ التنفيذ…',
                  presentation: CustomStatePresentation.compact,
                  showLoadingSkeleton: false,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
