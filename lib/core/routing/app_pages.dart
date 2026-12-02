import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/core/routing/middlewares/auth_guard.dart';
import 'package:netsales_dashboard/core/routing/app_routes.dart';
import 'package:netsales_dashboard/core/routing/middlewares/workspace_guard.dart';
import 'package:netsales_dashboard/core/routing/middlewares/platform_dashboard_guard.dart';
import 'package:netsales_dashboard/core/routing/middlewares/platform_network_directory_guard.dart';
import 'package:netsales_dashboard/core/routing/middlewares/platform_pos_directory_guard.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/bindings/platform_dashboard_binding.dart';
import 'package:netsales_dashboard/features/platform_dashboard/presentation/screens/platform_dashboard_screen.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/bindings/platform_network_directory_route_binding.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/screens/platform_network_directory_screen.dart';
import 'package:netsales_dashboard/features/platform_pos/presentation/bindings/platform_pos_directory_route_binding.dart';
import 'package:netsales_dashboard/features/platform_pos/presentation/screens/platform_pos_directory_foundation_screen.dart';
import 'package:netsales_dashboard/core/services/session_service.dart';
import 'package:netsales_dashboard/features/auth/presentation/bindings/forgot_password_binding.dart';
import 'package:netsales_dashboard/features/auth/presentation/bindings/login_binding.dart';
import 'package:netsales_dashboard/features/auth/presentation/bindings/reset_password_binding.dart';
import 'package:netsales_dashboard/features/auth/presentation/bindings/two_factor_auth_binding.dart';
import 'package:netsales_dashboard/features/auth/presentation/bindings/verify_otp_binding.dart';
import 'package:netsales_dashboard/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:netsales_dashboard/features/auth/presentation/screens/login_screen.dart';
import 'package:netsales_dashboard/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:netsales_dashboard/features/auth/presentation/screens/two_factor_auth_screen.dart';
import 'package:netsales_dashboard/features/auth/presentation/screens/verify_otp_screen.dart';
import 'package:netsales_dashboard/features/splash/presentation/bindings/splash_binding.dart';
import 'package:netsales_dashboard/features/splash/presentation/screens/splash_screen.dart';
import 'package:netsales_dashboard/widgets/charts/showcase/charts_showcase_binding.dart';
import 'package:netsales_dashboard/widgets/charts/showcase/charts_showcase_screen.dart';
import 'package:netsales_dashboard/widgets/data_grid/showcase/data_grid_showcase_binding.dart';
import 'package:netsales_dashboard/widgets/data_grid/showcase/data_grid_showcase_screen.dart';
import 'package:netsales_dashboard/widgets/feedback/states/custom_not_found_state.dart';
import 'package:netsales_dashboard/widgets/feedback/custom_unauthorized.dart';

/// ============================================================================
/// سجل صفحات ومسارات التطبيق (Application Pages Register)
/// ============================================================================
abstract final class AppPages {
  AppPages._();

  static const String initial = AppRoutes.initial;

  static final List<GetPage<dynamic>> routes = [
    // 1. مسار البداية والفحص الأولي (Splash)
    GetPage(
      name: AppRoutes.initial,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),

    GetPage(
      name: AppRoutes.aboutDeveloper,
      page: () => const Placeholder(),
      // binding: SplashBinding(),
    ),

    // Not Found
    GetPage(name: AppRoutes.notFound, page: () => const CustomNotFoundState()),

    // Unauthorized Access Rejection (Deep Link Defense)
    GetPage(
      name: AppRoutes.unauthorized,
      page: () => CustomUnauthorized(
        isSessionBlocked: SessionService.to.isAccessBlocked,
        onSessionBlockedLogout: () async {
          await SessionService.to.terminateSession();
          await Get.offAllNamed<void>(AppRoutes.login);
        },
      ),
    ),

    // ========================================================================
    // 3. مسارات المصادقة العامة (Auth Routes)
    // ========================================================================
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: LoginBinding(),
      middlewares: [GuestGuard()],
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordScreen(),
      binding: ForgotPasswordBinding(),
      middlewares: [GuestGuard()],
    ),
    GetPage(
      name: AppRoutes.verifyOtp,
      page: () => const VerifyOtpScreen(),
      binding: VerifyOtpBinding(),
    ),
    GetPage(
      name: AppRoutes.resetPassword,
      page: () => const ResetPasswordScreen(),
      binding: ResetPasswordBinding(),
    ),
    GetPage(
      name: AppRoutes.twoFactorAuth,
      page: () => const TwoFactorAuthScreen(),
      binding: TwoFactorAuthBinding(),
    ),

    // ========================================================================
    // 4. مسارات مساحات العمل التشغيلية المحمية (Workspace Shell Routes)
    // ========================================================================
    // مسار التوجيه الافتراضي للوحة التحكم (يتم اعتراضه وتوجيهه حسب مساحة المستخدم)
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const SizedBox.shrink(),
      middlewares: [AuthGuard(), WorkspaceGuard()],
    ),

    GetPage(
      name: AppRoutes.platformDashboard,
      page: () => const PlatformDashboardScreen(),
      binding: PlatformDashboardBinding(),
      middlewares: [AuthGuard(), PlatformDashboardGuard()],
    ),

    GetPage(
      name: AppRoutes.platformNetworks,
      page: () => const PlatformNetworkDirectoryScreen(),
      binding: PlatformNetworkDirectoryRouteBinding(),
      middlewares: [
        AuthGuard(),
        PlatformDashboardGuard(),
        PlatformNetworkDirectoryGuard(),
      ],
    ),

    GetPage(
      name: AppRoutes.platformPos,
      page: () => const PlatformPosDirectoryFoundationScreen(),
      binding: PlatformPosDirectoryRouteBinding(),
      middlewares: [
        AuthGuard(),
        PlatformDashboardGuard(),
        PlatformPosDirectoryGuard(),
      ],
    ),

    GetPage(
      name: AppRoutes.smsSettings,
      page: () => const Placeholder(),
      // binding:
    ),

    // Developer-only Syncfusion Charts showcase; omitted from release builds.
    if (kDebugMode)
      GetPage<dynamic>(
        name: AppRoutes.chartsShowcase,
        page: () => const ChartsShowcaseScreen(),
        binding: ChartsShowcaseBinding(),
      ),
    // Developer-only DataGrid showcase; omitted from release builds.
    if (kDebugMode)
      GetPage<dynamic>(
        name: AppRoutes.dataGridShowcase,
        page: () => const DataGridShowcaseScreen(),
        binding: DataGridShowcaseBinding(),
      ),
  ];
}
