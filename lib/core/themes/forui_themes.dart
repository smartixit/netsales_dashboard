import 'package:flutter/material.dart' hide ThemeExtension;
import 'package:flutter/services.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:material_ui/material_ui.dart' show ThemeExtension;
import 'package:netsales_dashboard/core/themes/app_breakpoints.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';

/// NetSales design-token adapter for the current Forui API.
///
/// The dashboard remains a desktop-first application. Forui receives the
/// existing brand palette, IBM typography, semantic states and responsive
/// breakpoints instead of its neutral starter theme.
abstract final class NetSalesForuiThemes {
  NetSalesForuiThemes._();

  static final ForuiThemeData light = _build(
    palette: AppColors.lightColors,
    brightness: Brightness.light,
    debugLabel: 'NetSales Platform Light',
  );

  static final ForuiThemeData dark = _build(
    palette: AppColors.darkColors,
    brightness: Brightness.dark,
    debugLabel: 'NetSales Platform Dark',
  );

  static ForuiThemeData _build({
    required AppColors palette,
    required Brightness brightness,
    required String debugLabel,
  }) {
    final colors = ForuiColors(
      brightness: brightness,
      systemOverlayStyle: brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      barrier: palette.scrim.withValues(
        alpha: brightness == Brightness.dark ? 0.48 : 0.32,
      ),
      background: palette.background,
      foreground: palette.onSurface,
      primary: palette.primary,
      primaryForeground: palette.onPrimary,
      secondary: palette.secondaryContainer,
      secondaryForeground: palette.onSecondaryContainer,
      muted: palette.surfaceVariant,
      mutedForeground: palette.onSurfaceVariant,
      destructive: palette.error,
      destructiveForeground: palette.onError,
      error: palette.error,
      errorForeground: palette.onError,
      card: palette.surfaceContainerLow,
      border: palette.outlineVariant,
      extensions: [
        AppForuiSemanticColors(
          success: palette.success,
          onSuccess: palette.onSuccess,
          successContainer: palette.successContainer,
          onSuccessContainer: palette.onSuccessContainer,
          warning: palette.warning,
          onWarning: palette.onWarning,
          warningContainer: palette.warningContainer,
          onWarningContainer: palette.onWarningContainer,
          info: palette.info,
          onInfo: palette.onInfo,
          infoContainer: palette.infoContainer,
          onInfoContainer: palette.onInfoContainer,
        ),
      ],
    );

    final typeface = ForuiTypeface.inherit(
      colors: colors,
      touch: false,
      fontFamily: AppTypography.fontFamily,
    );
    final typography = ForuiTypography(display: typeface, body: typeface);
    final style = ForuiStyle.inherit(
      colors: colors,
      typography: typography,
      touch: false,
    ).copyWith(
      borderRadius: const ForuiBorderRadius(
        xs2: BorderRadius.all(Radius.circular(4)),
        xs: BorderRadius.all(Radius.circular(6)),
        sm: BorderRadius.all(Radius.circular(8)),
        md: BorderRadius.all(Radius.circular(12)),
        lg: BorderRadius.all(Radius.circular(16)),
        xl: BorderRadius.all(Radius.circular(20)),
        xl2: BorderRadius.all(Radius.circular(24)),
        xl3: BorderRadius.all(Radius.circular(28)),
        pill: BorderRadius.all(Radius.circular(999)),
      ),
      pagePadding: const EdgeInsetsDelta.value(
        EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      ),
    );

    return ForuiThemeData(
      debugLabel: debugLabel,
      breakpoints: const ForuiBreakpoints(
        sm: AppBreakpoints.mobileMax,
        md: AppBreakpoints.tabletMax,
        lg: AppBreakpoints.desktopMax,
        xl: AppBreakpoints.desktopLargeMax,
        xl2: 1920,
      ),
      colors: colors,
      typography: typography,
      style: style,
      touch: false,
    );
  }
}

/// Semantic roles that are part of NetSales but are not in Forui's base palette.
@immutable
class AppForuiSemanticColors extends ThemeExtension<AppForuiSemanticColors> {
  const AppForuiSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color onInfoContainer;

  @override
  AppForuiSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? onInfoContainer,
  }) {
    return AppForuiSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
    );
  }

  @override
  AppForuiSemanticColors lerp(
    covariant AppForuiSemanticColors? other,
    double t,
  ) {
    if (other == null) return this;
    return AppForuiSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(
        onInfoContainer,
        other.onInfoContainer,
        t,
      )!,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AppForuiSemanticColors &&
            success == other.success &&
            onSuccess == other.onSuccess &&
            successContainer == other.successContainer &&
            onSuccessContainer == other.onSuccessContainer &&
            warning == other.warning &&
            onWarning == other.onWarning &&
            warningContainer == other.warningContainer &&
            onWarningContainer == other.onWarningContainer &&
            info == other.info &&
            onInfo == other.onInfo &&
            infoContainer == other.infoContainer &&
            onInfoContainer == other.onInfoContainer;
  }

  @override
  int get hashCode => Object.hash(
        success,
        onSuccess,
        successContainer,
        onSuccessContainer,
        warning,
        onWarning,
        warningContainer,
        onWarningContainer,
        info,
        onInfo,
        infoContainer,
        onInfoContainer,
      );
}

extension AppForuiColorsExtension on ForuiColors {
  AppForuiSemanticColors get netSales =>
      extension<AppForuiSemanticColors>();
}
