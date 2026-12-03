import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_elevation.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_bulk_action_dialogs.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';

class PlatformNetworkBulkActionsBar extends StatelessWidget {
  const PlatformNetworkBulkActionsBar({
    required this.selectedCount,
    required this.isTrashView,
    required this.isProcessing,
    required this.availableStatuses,
    required this.canDelete,
    required this.canRestore,
    required this.onClearSelection,
    required this.onBulkStatusRequested,
    required this.onBulkDeleteRequested,
    required this.onBulkRestoreRequested,
    super.key,
  });

  final int selectedCount;
  final bool isTrashView;
  final bool isProcessing;
  final List<NetworkStatus> availableStatuses;
  final bool canDelete;
  final bool canRestore;
  final VoidCallback onClearSelection;
  final void Function(NetworkStatus status, String reason) onBulkStatusRequested;
  final VoidCallback onBulkDeleteRequested;
  final VoidCallback onBulkRestoreRequested;

  @override
  Widget build(BuildContext context) {
    if (selectedCount == 0) return const SizedBox.shrink();
    final colors = context.colors;

    return Container(
      margin: EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            colors.primaryContainer.withValues(alpha: 0.72),
            colors.surfaceContainerHigh,
          ],
        ),
        borderRadius: AppRadius.xlRadius,
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.28),
        ),
        boxShadow: AppElevation.level2(context),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final actions = Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            alignment: WrapAlignment.end,
            children: [
              for (final status in availableStatuses)
                ForuiButton(
                  size: .sm,
                  variant: ForuiButtonVariant.outline,
                  onPress: isProcessing
                      ? null
                      : () async {
                          final reason =
                              await showPlatformNetworkBulkStatusReasonDialog(
                            context: context,
                            status: status,
                            selectedCount: selectedCount,
                          );
                          if (context.mounted && reason != null) {
                            onBulkStatusRequested(status, reason);
                          }
                        },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_statusIcon(status), size: 15),
                      SizedBox(width: AppSpacing.xs),
                      Text(status.label),
                    ],
                  ),
                ),
              if (isTrashView && canRestore)
                ForuiButton(
                  size: .sm,
                  onPress: isProcessing
                      ? null
                      : () async {
                          final confirmed =
                              await showPlatformNetworkBulkConfirmation(
                            context: context,
                            selectedCount: selectedCount,
                            isRestore: true,
                          );
                          if (context.mounted && confirmed) {
                            onBulkRestoreRequested();
                          }
                        },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.restore_rounded, size: 15),
                      SizedBox(width: 6),
                      Text('استعادة المحدد'),
                    ],
                  ),
                ),
              if (!isTrashView && canDelete)
                ForuiButton(
                  size: .sm,
                  variant: ForuiButtonVariant.destructive,
                  onPress: isProcessing
                      ? null
                      : () async {
                          final confirmed =
                              await showPlatformNetworkBulkConfirmation(
                            context: context,
                            selectedCount: selectedCount,
                            isRestore: false,
                          );
                          if (context.mounted && confirmed) {
                            onBulkDeleteRequested();
                          }
                        },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.delete_outline_rounded, size: 15),
                      SizedBox(width: 6),
                      Text('حذف المحدد'),
                    ],
                  ),
                ),
              ForuiButton(
                size: .sm,
                variant: ForuiButtonVariant.ghost,
                onPress: isProcessing ? null : onClearSelection,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.close_rounded, size: 15),
                    SizedBox(width: 6),
                    Text('إلغاء التحديد'),
                  ],
                ),
              ),
            ],
          );

          final selection = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: AppRadius.mdRadius,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.checklist_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$selectedCount شبكة محددة',
                    style: AppTypography.titleSmall.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'الإجراءات ستطبق على العناصر المحددة فقط',
                    style: AppTypography.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          );

          if (constraints.maxWidth >= 900) {
            return Row(
              children: [
                Expanded(child: selection),
                Flexible(child: actions),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              selection,
              SizedBox(height: AppSpacing.md),
              actions,
            ],
          );
        },
      ),
    );
  }

  IconData _statusIcon(NetworkStatus status) => switch (status) {
    NetworkStatus.active => Icons.check_circle_outline_rounded,
    NetworkStatus.inactive => Icons.pause_circle_outline_rounded,
    NetworkStatus.banned => Icons.block_rounded,
    NetworkStatus.pending => Icons.hourglass_empty_rounded,
    NetworkStatus.rejected => Icons.cancel_outlined,
    NetworkStatus.unknown => Icons.help_outline_rounded,
  };
}
