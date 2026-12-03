import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_elevation.dart';
import 'package:netsales_dashboard/core/themes/app_gradients.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_detail_pane.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_queue_pane.dart';

class PlatformNetworkReviewWorkbench extends StatelessWidget {
  const PlatformNetworkReviewWorkbench({
    required this.networks,
    required this.selectedNetwork,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.isQueueLoading,
    required this.isDetailLoading,
    required this.isProcessing,
    required this.pendingCount,
    required this.canApprove,
    required this.canReject,
    required this.canViewBilling,
    required this.commercialController,
    required this.onCreateSubscriptionRequested,
    required this.onApproveTrialRequested,
    required this.queueError,
    required this.operationError,
    required this.operationMessage,
    required this.nextCursor,
    required this.previousCursor,
    required this.onClose,
    required this.onRefresh,
    required this.onNextPage,
    required this.onPreviousPage,
    required this.onSelectNetwork,
    required this.onApprove,
    required this.onReject,
    super.key,
  });

  final List<PlatformNetworkReviewEntity> networks;
  final PlatformNetworkReviewEntity? selectedNetwork;
  final String searchQuery;
  final ValueChanged<TextEditingValue> onSearchChanged;
  final bool isQueueLoading;
  final bool isDetailLoading;
  final bool isProcessing;
  final int pendingCount;
  final bool canApprove;
  final bool canReject;
  final bool canViewBilling;
  final PlatformNetworkCommercialController commercialController;
  final VoidCallback onCreateSubscriptionRequested;
  final ValueChanged<int> onApproveTrialRequested;
  final String? queueError;
  final String? operationError;
  final String? operationMessage;
  final String? nextCursor;
  final String? previousCursor;
  final VoidCallback onClose;
  final VoidCallback onRefresh;
  final VoidCallback onNextPage;
  final VoidCallback onPreviousPage;
  final ValueChanged<int> onSelectNetwork;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final queue = PlatformNetworkQueuePane(
      networks: networks,
      selectedNetworkId: selectedNetwork?.id,
      searchQuery: searchQuery,
      onSearchChanged: onSearchChanged,
      isLoading: isQueueLoading,
      errorMessage: queueError,
      nextCursor: nextCursor,
      previousCursor: previousCursor,
      onSelectNetwork: onSelectNetwork,
      onRefresh: onRefresh,
      onNextPage: onNextPage,
      onPreviousPage: onPreviousPage,
    );
    final detail = PlatformNetworkDetailPane(
      network: selectedNetwork,
      isLoading: isDetailLoading,
      isProcessing: isProcessing || isDetailLoading,
      canApprove: canApprove,
      canReject: canReject,
      canViewBilling: canViewBilling,
      commercialController: commercialController,
      onCreateSubscriptionRequested: onCreateSubscriptionRequested,
      onApproveTrialRequested: onApproveTrialRequested,
      errorMessage: operationError,
      operationMessage: operationMessage,
      onApprove: onApprove,
      onReject: onReject,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1040;
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.xs,
              end: AppSpacing.xs,
              top: AppSpacing.xs,
              bottom: AppSpacing.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ReviewHero(
                  pendingCount: pendingCount,
                  visibleCount: networks.length,
                  onClose: onClose,
                  onRefresh: onRefresh,
                  isRefreshing: isQueueLoading,
                ),
                SizedBox(height: AppSpacing.lg),
                if (wide)
                  SizedBox(
                    height: 710,
                    child: ForuiResizable(
                      axis: Axis.horizontal,
                      crossAxisExtent: 710,
                      children: [
                        ForuiResizableRegion.flex(
                          flex: 7,
                          minFlex: 5,
                          builder: (_, _, _) => detail,
                        ),
                        ForuiResizableRegion.flex(
                          flex: 4,
                          minFlex: 3,
                          builder: (_, _, _) => queue,
                        ),
                      ],
                    ),
                  )
                else ...[
                  SizedBox(height: 440, child: queue),
                  SizedBox(height: AppSpacing.lg),
                  SizedBox(height: 720, child: detail),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ReviewHero extends StatelessWidget {
  const _ReviewHero({
    required this.pendingCount,
    required this.visibleCount,
    required this.onClose,
    required this.onRefresh,
    required this.isRefreshing,
  });

  final int pendingCount;
  final int visibleCount;
  final VoidCallback onClose;
  final VoidCallback onRefresh;
  final bool isRefreshing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.entitySapphire(context),
        borderRadius: AppRadius.xxlRadius,
        border: Border.all(
          color: colors.executiveGoldAccent.withValues(alpha: 0.28),
        ),
        boxShadow: AppElevation.level3(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -54,
            top: -82,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 1.5,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 700;
                final heading = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.fact_check_outlined,
                          size: 17,
                          color: colors.executiveGoldAccent,
                        ),
                        SizedBox(width: AppSpacing.xs),
                        Text(
                          'PLATFORM REVIEW WORKFLOW',
                          style: AppTypography.caption.copyWith(
                            color: colors.executiveGoldAccent,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      'مركز مراجعة الشبكات',
                      style: AppTypography.displaySmall.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xs),
                    Text(
                      'افحص بيانات التسجيل وسجل القرار، ثم اعتمد الطلب أو ارفضه بسبب موثق.',
                      style: AppTypography.bodyLarge.copyWith(
                        color: Colors.white.withValues(alpha: 0.82),
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        _ReviewMetric(
                          label: 'طلبات معلقة بالمنصة',
                          value: pendingCount.toString(),
                          icon: Icons.pending_actions_rounded,
                        ),
                        _ReviewMetric(
                          label: 'المعروض في الصفحة',
                          value: visibleCount.toString(),
                          icon: Icons.inbox_outlined,
                        ),
                      ],
                    ),
                  ],
                );

                final actions = Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    ForuiButton(
                      variant: ForuiButtonVariant.outline,
                      onPress: isRefreshing ? null : onRefresh,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isRefreshing)
                            const SizedBox.square(
                              dimension: 14,
                              child: ForuiCircularProgress(),
                            )
                          else
                            const Icon(Icons.refresh_rounded, size: 16),
                          SizedBox(width: AppSpacing.xs),
                          const Text('تحديث قائمة الانتظار'),
                        ],
                      ),
                    ),
                    ForuiButton(
                      variant: ForuiButtonVariant.ghost,
                      onPress: onClose,
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.dashboard_outlined, size: 16),
                          SizedBox(width: 6),
                          Text('العودة للوحة التحكم'),
                        ],
                      ),
                    ),
                  ],
                );

                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heading,
                      SizedBox(height: AppSpacing.lg),
                      actions,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 7, child: heading),
                    SizedBox(width: AppSpacing.xl),
                    Expanded(flex: 4, child: actions),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewMetric extends StatelessWidget {
  const _ReviewMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 158),
    padding: EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.075),
      borderRadius: AppRadius.lgRadius,
      border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 19, color: context.colors.executiveGoldAccent),
        SizedBox(width: AppSpacing.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: AppTypography.headlineMedium.copyWith(
                color: Colors.white,
              ),
            ),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: Colors.white.withValues(alpha: 0.78),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
