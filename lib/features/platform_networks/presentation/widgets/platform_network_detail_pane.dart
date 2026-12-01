import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/core/presentation/enums/semantic_tone.dart';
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
    final statusPresentation = network == null
        ? null
        : EnumPresentationRegistry.resolveNetworkStatus(
            network!.status,
            serverLabel: network!.statusLabel,
          );

    return ForuiCard(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'ملف مراجعة الشبكة',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              if (network != null)
                ForuiBadge(
                  variant: switch (statusPresentation!.tone) {
                    SemanticTone.success || SemanticTone.primary =>
                      ForuiBadgeVariant.primary,
                    SemanticTone.danger => ForuiBadgeVariant.destructive,
                    _ => ForuiBadgeVariant.secondary,
                  },
                  child: Text(statusPresentation!.label),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (isLoading)
            const Expanded(child: Center(child: ForuiCircularProgress()))
          else if (network == null)
            const Expanded(
              child: Center(
                child: ForuiAlert(
                  title: Text('اختر طلبًا لمراجعته'),
                  subtitle: Text(
                    'ستظهر هنا بيانات الشبكة وقرار المراجعة والإجراءات المرتبطة بها.',
                  ),
                ),
              ),
            )
          else ...[
            Row(
              children: [
                ForuiAvatar.raw(
                  child: Text(
                    network!.name.isEmpty
                        ? 'N'
                        : network!.name.substring(0, 1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        network!.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        network!.holderName ?? 'بيانات المالك غير متاحة',
                        style: context.theme.typography.body.sm.copyWith(
                          color: context.theme.colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: 12),
              ForuiAlert(
                variant: ForuiAlertVariant.destructive,
                title: const Text('تعذر تنفيذ الإجراء'),
                subtitle: Text(errorMessage!),
              ),
            ],
            if (operationMessage != null) ...[
              const SizedBox(height: 12),
              ForuiAlert(
                title: const Text('تم تحديث حالة الطلب'),
                subtitle: Text(operationMessage!),
              ),
            ],
            const SizedBox(height: 12),
            Expanded(
              child: ForuiTabs(
                scrollable: true,
                children: [
                  ForuiTabEntry(
                    label: const Text('بيانات الطلب'),
                    child: PlatformNetworkProfileTab(network: network!),
                  ),
                  ForuiTabEntry(
                    label: const Text('قرار المراجعة'),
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
            if (network!.status == NetworkStatus.pending && (canApprove || canReject)) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (canReject)
                    Expanded(
                      child: ForuiButton(
                        variant: ForuiButtonVariant.destructive,
                        onPress: isProcessing ? null : onReject,
                        child: const Text('رفض الطلب'),
                      ),
                    ),
                  if (canReject && canApprove) const SizedBox(width: 10),
                  if (canApprove)
                    Expanded(
                      child: ForuiButton(
                        onPress: isProcessing ? null : onApprove,
                        child: const Text('اعتماد الشبكة'),
                      ),
                    ),
                ],
              ),
            ],
            if (network!.status == NetworkStatus.active) ...[
              const SizedBox(height: 12),
              ForuiAlert(
                title: const Text('الشبكة معتمدة ونشطة'),
                subtitle: const Text(
                  'تم تفعيل الشبكة ومالكها وأجهزته وإعدادات الشبكة الأساسية. لم يبدأ اشتراك أو تجربة تلقائيًا.',
                ),
              ),
            ],
          ],
        ],
      ),
    ),
    );
  }
}
