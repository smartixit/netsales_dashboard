import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';

enum _NetworkRowAction { edit, delete }

class PlatformNetworkRowActions extends StatelessWidget {
  const PlatformNetworkRowActions({
    required this.network,
    required this.onStatusRequested,
    required this.onEditRequested,
    required this.onDeleteRequested,
    super.key,
  });

  final PlatformNetworkDirectoryEntity network;
  final void Function(PlatformNetworkDirectoryEntity, NetworkStatus)?
      onStatusRequested;
  final ValueChanged<PlatformNetworkDirectoryEntity>? onEditRequested;
  final ValueChanged<PlatformNetworkDirectoryEntity>? onDeleteRequested;

  List<NetworkStatus> get _allowedTransitions =>
      switch (NetworkStatus.fromWire(network.status)) {
        NetworkStatus.active => const [
          NetworkStatus.inactive,
          NetworkStatus.banned,
        ],
        NetworkStatus.inactive => const [
          NetworkStatus.active,
          NetworkStatus.banned,
        ],
        NetworkStatus.banned => const [NetworkStatus.inactive],
        NetworkStatus.pending ||
        NetworkStatus.rejected ||
        NetworkStatus.unknown => const [],
      };

  @override
  Widget build(BuildContext context) {
    final current = NetworkStatus.fromWire(network.status);
    final presentation = EnumPresentationRegistry.resolveNetworkStatus(
      current,
      serverLabel: network.statusLabel,
    );
    final transitions = _allowedTransitions;
    final colors = context.colors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onStatusRequested != null && transitions.isNotEmpty)
          PopupMenuButton<NetworkStatus>(
            tooltip: 'تغيير الحالة التشغيلية',
            onSelected: (status) => onStatusRequested?.call(network, status),
            itemBuilder: (context) => transitions.map((status) {
              final item = EnumPresentationRegistry.resolveNetworkStatus(status);
              return PopupMenuItem<NetworkStatus>(
                value: status,
                child: Row(
                  children: [
                    Icon(item.icon, size: 17, color: _toneColor(context, status)),
                    SizedBox(width: AppSpacing.sm),
                    Text(item.label, style: AppTypography.bodySmall),
                  ],
                ),
              );
            }).toList(growable: false),
            child: Container(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.xs,
                AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: AppRadius.fullRadius,
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomStatusBadge.fromPresentation(
                    presentation,
                    isCompact: true,
                    showDot: true,
                  ),
                  SizedBox(width: AppSpacing.xxs),
                  Icon(Icons.expand_more_rounded,
                      size: 17, color: colors.onSurfaceVariant),
                ],
              ),
            ),
          )
        else
          CustomStatusBadge.fromPresentation(
            presentation,
            isCompact: true,
            showDot: true,
          ),
        if (onEditRequested != null || onDeleteRequested != null)
          PopupMenuButton<_NetworkRowAction>(
            tooltip: 'المزيد من إجراءات الشبكة',
            icon: Icon(Icons.more_horiz_rounded,
                color: colors.onSurfaceVariant, size: 21),
            onSelected: (action) {
              switch (action) {
                case _NetworkRowAction.edit:
                  onEditRequested?.call(network);
                  break;
                case _NetworkRowAction.delete:
                  onDeleteRequested?.call(network);
                  break;
              }
            },
            itemBuilder: (context) => [
              if (onEditRequested != null)
                const PopupMenuItem(
                  value: _NetworkRowAction.edit,
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 17),
                      SizedBox(width: 9),
                      Text('تعديل بيانات الشبكة'),
                    ],
                  ),
                ),
              if (onDeleteRequested != null)
                PopupMenuItem(
                  value: _NetworkRowAction.delete,
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded,
                          size: 17, color: colors.error),
                      SizedBox(width: 9),
                      Text('نقل إلى سلة المحذوفات',
                          style: TextStyle(color: colors.error)),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Color _toneColor(BuildContext context, NetworkStatus status) {
    final colors = context.colors;
    return switch (status) {
      NetworkStatus.active => colors.success,
      NetworkStatus.inactive => colors.onSurfaceVariant,
      NetworkStatus.pending => colors.warning,
      NetworkStatus.rejected || NetworkStatus.banned => colors.error,
      NetworkStatus.unknown => colors.onSurfaceVariant,
    };
  }
}
