import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';

class PlatformNetworkDecisionTab extends StatelessWidget {
  const PlatformNetworkDecisionTab({
    required this.network,
    super.key,
  });

  final PlatformNetworkReviewEntity network;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        top: AppSpacing.md,
        bottom: AppSpacing.md,
        end: AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (network.status == NetworkStatus.pending)
            const ForuiAlert(
              title: Text('أثر قرار الاعتماد'),
              subtitle: Text(
                'الموافقة تُنشّط الشبكة وحساب مالكها وأجهزته، وتجهّز محفظة الشبكة وإعدادات الرسائل الأساسية. لا ينشأ اشتراك ولا تبدأ تجربة تلقائياً؛ تبدأ الخطوة التجارية من Billing بشكل مستقل.',
              ),
            )
          else if (network.status == NetworkStatus.rejected)
            ForuiAlert(
              variant: ForuiAlertVariant.destructive,
              title: const Text('قرار الرفض المسجل'),
              subtitle: Text(
                network.rejectionReason?.isNotEmpty == true
                    ? network.rejectionReason!
                    : 'لم يُرجع الخادم سبب رفض محفوظاً.',
              ),
            )
          else if (network.status == NetworkStatus.active)
            const ForuiAlert(
              title: Text('الشبكة في الحالة النشطة'),
              subtitle: Text(
                'يُعرض أدناه تاريخ القرار إن كان مسجلاً في سجل الشبكة. لا يعني الاعتماد وجود اشتراك أو تجربة نشطة.',
              ),
            ),
          SizedBox(height: AppSpacing.lg),
          Text(
            'التسلسل الزمني للطلب',
            style: AppTypography.titleMedium.copyWith(
              color: colors.onSurface,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          _DecisionTimelineEntry(
            icon: Icons.assignment_turned_in_outlined,
            title: 'استلام طلب تسجيل الشبكة',
            subtitle: 'تاريخ إنشاء سجل الشبكة',
            date: network.createdAt,
            tone: colors.info,
          ),
          if (network.approvedAt != null)
            _DecisionTimelineEntry(
              icon: Icons.verified_outlined,
              title: 'اعتماد الشبكة',
              subtitle: 'تاريخ الاعتماد المحفوظ في الخادم',
              date: network.approvedAt,
              tone: colors.success,
            ),
          if (network.rejectedAt != null)
            _DecisionTimelineEntry(
              icon: Icons.block_outlined,
              title: 'رفض طلب الشبكة',
              subtitle: 'تاريخ الرفض المحفوظ في الخادم',
              date: network.rejectedAt,
              tone: colors.error,
            ),
          SizedBox(height: AppSpacing.md),
          Container(
            padding: EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: AppRadius.mdRadius,
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Row(
              children: [
                Icon(Icons.policy_outlined, color: colors.primary, size: 18),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'الحالة الحالية وفق الخادم',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ),
                Text(
                  network.statusLabel,
                  style: AppTypography.labelMedium.copyWith(
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ),
          if (network.rejectionReason?.isNotEmpty == true) ...[
            SizedBox(height: AppSpacing.md),
            Container(
              padding: EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.error.withValues(alpha: 0.06),
                borderRadius: AppRadius.mdRadius,
                border: Border.all(
                  color: colors.error.withValues(alpha: 0.20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'سبب الرفض',
                    style: AppTypography.labelMedium.copyWith(
                      color: colors.error,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    network.rejectionReason!,
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DecisionTimelineEntry extends StatelessWidget {
  const _DecisionTimelineEntry({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.tone,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? date;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.10),
              borderRadius: AppRadius.mdRadius,
              border: Border.all(color: tone.withValues(alpha: 0.22)),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 18, color: tone),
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
                    title,
                    style: AppTypography.titleSmall.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xxs),
                  Text(
                    subtitle,
                    style: AppTypography.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    date ?? 'غير مسجل',
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
