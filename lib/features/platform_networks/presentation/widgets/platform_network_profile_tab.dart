import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_gradients.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/widgets/images/custom_cached_image.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';

class PlatformNetworkProfileTab extends StatelessWidget {
  const PlatformNetworkProfileTab({
    required this.network,
    super.key,
  });

  final PlatformNetworkReviewEntity network;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final status = EnumPresentationRegistry.resolveNetworkStatus(
      network.status,
      serverLabel: network.statusLabel,
    );

    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        top: AppSpacing.md,
        bottom: AppSpacing.md,
        end: AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              gradient: AppGradients.accentHero3(context, colors.primary),
              borderRadius: AppRadius.lgRadius,
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: CustomCachedImage.logo(
                    url: network.logoUrl,
                    size: 62,
                    fallbackText: network.name.isEmpty
                        ? 'N'
                        : network.name.substring(0, 1),
                    fallbackTextStyle: AppTypography.headlineMedium.copyWith(
                      color: colors.primary,
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'بيانات مقدم الطلب',
                        style: AppTypography.titleMedium.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xxs),
                      Text(
                        network.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headlineSmall.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Text(
                        network.networkUuid.isEmpty
                            ? 'المعرف الرسمي غير متاح'
                            : network.networkUuid,
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                CustomStatusBadge.fromPresentation(
                  status,
                  isCompact: true,
                  showDot: true,
                ),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth < 520
                  ? constraints.maxWidth
                  : (constraints.maxWidth - AppSpacing.sm) / 2;
              final fields = <Widget>[
                _DossierField(
                  width: width,
                  icon: Icons.person_outline_rounded,
                  label: 'مالك الشبكة',
                  value: network.holderName,
                ),
                _DossierField(
                  width: width,
                  icon: Icons.phone_outlined,
                  label: 'رقم الهاتف',
                  value: network.phoneNumber,
                ),
                _DossierField(
                  width: width,
                  icon: Icons.alternate_email_rounded,
                  label: 'البريد الإلكتروني',
                  value: network.email,
                ),
                _DossierField(
                  width: width,
                  icon: Icons.location_on_outlined,
                  label: 'العنوان',
                  value: network.address,
                ),
                _DossierField(
                  width: width,
                  icon: Icons.map_outlined,
                  label: 'المحافظة',
                  value: network.governorate,
                ),
                _DossierField(
                  width: width,
                  icon: Icons.location_city_outlined,
                  label: 'المديرية',
                  value: network.directorate,
                ),
                _DossierField(
                  width: width,
                  icon: Icons.calendar_today_outlined,
                  label: 'تاريخ تقديم الطلب',
                  value: network.createdAt,
                ),
              ];
              return Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: fields,
              );
            },
          ),
          SizedBox(height: AppSpacing.md),
          ForuiAlert(
            title: const Text('حدود بيانات المراجعة'),
            subtitle: const Text(
              'تعرض هذه الصفحة بيانات NetworkResource كما هي. تعديل ملف الشبكة أو حذفها ليس من صلاحيات لوحة المنصة وفق سياسة الخادم الحالية.',
            ),
          ),
        ],
      ),
    );
  }
}

class _DossierField extends StatelessWidget {
  const _DossierField({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
  });

  final double width;
  final IconData icon;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      width: width,
      child: Container(
        constraints: const BoxConstraints(minHeight: 90),
        padding: EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: AppRadius.mdRadius,
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: colors.primary),
                SizedBox(width: AppSpacing.xs),
                Text(
                  label,
                  style: AppTypography.caption.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.sm),
            Text(
              value?.trim().isNotEmpty == true ? value! : 'غير متاح',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyMedium.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
