import 'package:flutter/material.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/routing/app_routes.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';

/// ============================================================================
/// شاشة الرفض والتنبيه الأمني (Custom Unauthorized Screen)
/// ============================================================================
/// تظهر عند محاولة الوصول المباشر (Deep Links) إلى مسار غير مصرح به للمستخدم.
class CustomUnauthorized extends StatelessWidget {
  const CustomUnauthorized({
    super.key,
    this.isSessionBlocked = false,
    this.onSessionBlockedLogout,
  });

  final bool isSessionBlocked;
  final Future<void> Function()? onSessionBlockedLogout;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ForuiScaffold(
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(AppSpacing.xxl),
                decoration: BoxDecoration(
                  color: colors.warning.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.security_rounded,
                  size: 64.r,
                  color: colors.warning,
                ),
              ),
              AppSpacing.vLg,
              Text(
                'غير مصرح بالوصول',
                style: AppTypography.titleLarge.copyWith(
                  color: colors.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              AppSpacing.vSm,
              Text(
                isSessionBlocked
                    ? 'تم رفض الوصول إلى الحساب أو الجهاز من الخادم. يمكنك إنهاء الجلسة والمحاولة بحساب آخر.'
                    : 'ليس لديك الصلاحية الكافية للوصول إلى هذا المسار أو تنفيذ هذا الإجراء.',
                style: AppTypography.bodyMedium.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              AppSpacing.vXl,
              ForuiButton(
                variant: FButtonVariant.primary,
                onPress: () async {
                  if (isSessionBlocked) {
                    await onSessionBlockedLogout?.call();
                    return;
                  }
                  await Get.offAllNamed<void>(AppRoutes.dashboard);
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(isSessionBlocked ? Icons.logout_rounded : Icons.home_rounded),
                    AppSpacing.hXs,
                    Text(isSessionBlocked ? 'تسجيل الخروج' : 'العودة للرئيسية'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
