import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_elevation.dart';
import 'package:netsales_dashboard/core/themes/app_gradients.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation.dart';
import 'package:netsales_dashboard/core/presentation/enums/semantic_tone.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_action_menus.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_edit_dialog.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';
import 'package:netsales_dashboard/widgets/images/custom_cached_image.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_relationship_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_callbacks.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_view_data.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_relationship_history.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_members_panel.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_member_security_controller.dart';

class PlatformNetworkDetailsContent extends StatelessWidget {
  const PlatformNetworkDetailsContent({
    required this.data,
    required this.callbacks,
    required this.network,
    required this.memberSecurityController,
    super.key,
  });

  final PlatformNetworkDirectoryViewData data;
  final PlatformNetworkDirectoryCallbacks callbacks;
  final PlatformNetworkDirectoryEntity network;
  final PlatformNetworkMemberSecurityController memberSecurityController;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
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
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ForuiButton(
                variant: ForuiButtonVariant.ghost,
                onPress: callbacks.onBack,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_forward_rounded, size: 17),
                    SizedBox(width: 7),
                    Text('العودة إلى دليل الشبكات'),
                  ],
                ),
              ),
            ),
            SizedBox(height: AppSpacing.md),
            _NetworkIdentityHero(
              network: network,
              statusPresentation: data.networkStatusPresentation,
            ),
            if ((data.canChangeNetworkStatus &&
                    data.gridSource
                        .availableTransitionsFor(network)
                        .isNotEmpty) ||
                data.canEditNetwork ||
                data.canDeleteNetwork) ...[
              SizedBox(height: AppSpacing.md),
              _NetworkDossierCommandBar(
                data: data,
                callbacks: callbacks,
                network: network,
              ),
            ],
            if (data.detailErrorMessage != null) ...[
              SizedBox(height: AppSpacing.md),
              ForuiAlert(
                variant: ForuiAlertVariant.destructive,
                title: const Text('تعذر تحديث تفاصيل العلاقة'),
                subtitle: Text(data.detailErrorMessage!),
              ),
            ],
            SizedBox(height: AppSpacing.lg),
            _NetworkDossierNavigation(data: data, callbacks: callbacks),
            SizedBox(height: AppSpacing.lg),
            if (data.selectedTab == PlatformNetworkDetailTab.overview)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final profile = _NetworkProfilePanel(
                        network: network,
                        statusPresentation: data.networkStatusPresentation,
                      );
                      final relationships = _NetworkRelationshipsPanel(
                        data: data,
                        callbacks: callbacks,
                      );
                      if (constraints.maxWidth >= 1080) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: profile),
                            SizedBox(width: AppSpacing.lg),
                            Expanded(flex: 7, child: relationships),
                          ],
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          profile,
                          SizedBox(height: AppSpacing.lg),
                          relationships,
                        ],
                      );
                    },
                  ),
                  if (network.rejectionReason?.isNotEmpty == true) ...[
                    SizedBox(height: AppSpacing.lg),
                    ForuiAlert(
                      variant: ForuiAlertVariant.destructive,
                      title: const Text('سبب الرفض المسجل'),
                      subtitle: Text(network.rejectionReason!),
                    ),
                  ],
                ],
              ),
            if (data.selectedTab == PlatformNetworkDetailTab.relationships)
              _NetworkRelationshipsPanel(data: data, callbacks: callbacks),
            if (data.selectedTab == PlatformNetworkDetailTab.members &&
                data.canViewNetworkMembers)
              PlatformNetworkMembersPanel(
                data: data,
                callbacks: callbacks,
                securityController: memberSecurityController,
              ),
            if ((data.selectedTab == PlatformNetworkDetailTab.agreements ||
                    data.selectedTab == PlatformNetworkDetailTab.events) &&
                data.selectedRelationship != null)
              PlatformNetworkRelationshipHistory(
                data: data,
                callbacks: callbacks,
                relationshipName: data.selectedRelationship!.posName,
              ),
            if ((data.selectedTab == PlatformNetworkDetailTab.agreements ||
                    data.selectedTab == PlatformNetworkDetailTab.events) &&
                data.selectedRelationship == null)
              const ForuiAlert(
                title: Text('اختر نقطة بيع أولاً'),
                subtitle: Text(
                  'انتقل إلى تبويب العلاقات وحدد نقطة البيع لعرض الاتفاقيات وسجل الأحداث الخاص بها.',
                ),
              ),
            SizedBox(height: AppSpacing.md),
            Text(
              'ملحوظة: يعرض هذا الملف بيانات الشبكة وروابط نقاط البيع وسجلات العلاقة كما وردت من الخادم. لا تُعد هذه الصفحة بديلاً عن إدارة العضويات أو الالتزامات التجارية.',
              style: AppTypography.caption.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NetworkDossierCommandBar extends StatelessWidget {
  const _NetworkDossierCommandBar({
    required this.data,
    required this.callbacks,
    required this.network,
  });

  final PlatformNetworkDirectoryViewData data;
  final PlatformNetworkDirectoryCallbacks callbacks;
  final PlatformNetworkDirectoryEntity network;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final availableStatuses = data.canChangeNetworkStatus
        ? data.gridSource.availableTransitionsFor(network)
        : const <NetworkStatus>[];

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [colors.surfaceContainerLow, colors.surface],
        ),
        borderRadius: AppRadius.xlRadius,
        border: Border.all(color: colors.outlineVariant),
        boxShadow: AppElevation.level1(context),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 680;
          final actions = Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (data.canChangeNetworkStatus)
                PlatformNetworkStatusActionMenu(
                  network: network,
                  availableStatuses: availableStatuses,
                  showStatusBadge: false,
                  triggerLabel: 'تغيير الحالة',
                  onStatusChanged: (status, reason) => callbacks
                      .onNetworkStatusRequested(network, status, reason),
                ),
              if (data.canEditNetwork)
                ForuiButton(
                  size: .sm,
                  variant: ForuiButtonVariant.outline,
                  onPress: () async {
                    final fields = await showPlatformNetworkEditDialog(
                      context,
                      network,
                    );
                    if (context.mounted && fields != null) {
                      callbacks.onNetworkEditRequested(network, fields);
                    }
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit_outlined, size: 15),
                      SizedBox(width: 6),
                      Text('تعديل البيانات'),
                    ],
                  ),
                ),
              if (data.canDeleteNetwork)
                PlatformNetworkRowActionsMenu(
                  onDelete: () async {
                    final confirmed =
                        await showPlatformNetworkDeleteConfirmation(
                          context: context,
                        );
                    if (context.mounted && confirmed) {
                      callbacks.onNetworkDeleteRequested(network);
                    }
                  },
                  canEdit: false,
                  canDelete: true,
                  canRestore: false,
                ),
            ],
          );

          final heading = SizedBox(
            width: compact ? constraints.maxWidth : 280,
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.10),
                    borderRadius: AppRadius.mdRadius,
                  ),
                  child: Icon(
                    Icons.tune_rounded,
                    size: 17,
                    color: colors.primary,
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'إدارة الشبكة',
                        style: AppTypography.labelLarge.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'إجراءات دورة الحياة المتاحة حسب صلاحياتك',
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading,
                SizedBox(height: AppSpacing.sm),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: actions,
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: heading),
              SizedBox(width: AppSpacing.md),
              actions,
            ],
          );
        },
      ),
    );
  }
}

class _NetworkDossierNavigation extends StatelessWidget {
  const _NetworkDossierNavigation({
    required this.data,
    required this.callbacks,
  });

  final PlatformNetworkDirectoryViewData data;
  final PlatformNetworkDirectoryCallbacks callbacks;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tabs =
        <({PlatformNetworkDetailTab value, String label, IconData icon})>[
          (
            value: PlatformNetworkDetailTab.overview,
            label: 'نظرة عامة',
            icon: Icons.dashboard_outlined,
          ),
          (
            value: PlatformNetworkDetailTab.relationships,
            label: 'نقاط البيع',
            icon: Icons.account_tree_outlined,
          ),
          if (data.canViewAgreements)
            (
              value: PlatformNetworkDetailTab.agreements,
              label: 'الاتفاقيات',
              icon: Icons.description_outlined,
            ),
          if (data.canViewEvents)
            (
              value: PlatformNetworkDetailTab.events,
              label: 'سجل الأحداث',
              icon: Icons.history_rounded,
            ),
          if (data.canViewNetworkMembers)
            (
              value: PlatformNetworkDetailTab.members,
              label: 'المستخدمون',
              icon: Icons.groups_2_outlined,
            ),
        ];

    return Container(
      padding: EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadius.xlRadius,
        border: Border.all(color: colors.outlineVariant),
        boxShadow: AppElevation.level1(context),
      ),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: tabs
            .map((tab) {
              final selected = data.selectedTab == tab.value;
              return ForuiButton(
                size: .sm,
                variant: selected
                    ? ForuiButtonVariant.primary
                    : ForuiButtonVariant.ghost,
                onPress: () => callbacks.onDetailTabChanged(tab.value),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(tab.icon, size: 16),
                    SizedBox(width: AppSpacing.xs),
                    Text(tab.label),
                  ],
                ),
              );
            })
            .toList(growable: false),
      ),
    );
  }
}

class _NetworkIdentityHero extends StatelessWidget {
  const _NetworkIdentityHero({
    required this.network,
    required this.statusPresentation,
  });

  final PlatformNetworkDirectoryEntity network;
  final EnumPresentation statusPresentation;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.entityCardGradient(context, network.id),
        borderRadius: AppRadius.xxlRadius,
        border: Border.all(
          color: colors.executiveGoldAccent.withValues(alpha: 0.30),
        ),
        boxShadow: AppElevation.level3(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -58,
            top: -74,
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.10),
                  width: 1.5,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: AppRadius.lgRadius,
                    border: Border.all(
                      color: colors.executiveGoldAccent.withValues(alpha: 0.45),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: CustomCachedImage.logo(
                      url: network.logoUrl,
                      size: 70,
                      fallbackText: network.name.isEmpty
                          ? 'N'
                          : network.name.substring(0, 1),
                      fallbackTextStyle: AppTypography.headlineMedium.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NETWORK PROFILE',
                        style: AppTypography.caption.copyWith(
                          color: colors.executiveGoldAccent,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Text(
                        network.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headlineLarge.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Text(
                        network.networkUuid.isEmpty
                            ? 'المعرف الرسمي غير متاح'
                            : network.networkUuid,
                        style: AppTypography.bodySmall.copyWith(
                          color: Colors.white.withValues(alpha: 0.76),
                        ),
                      ),
                      SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          CustomStatusBadge.fromPresentation(
                            statusPresentation,
                            isCompact: false,
                            showDot: true,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.12,
                            ),
                            foregroundColor: Colors.white,
                            borderColor: Colors.white.withValues(alpha: 0.28),
                          ),
                          _HeroMeta(
                            icon: Icons.person_outline_rounded,
                            label: network.holderName ?? 'المالك غير محدد',
                          ),
                          if (network.phoneNumber?.isNotEmpty == true)
                            _HeroMeta(
                              icon: Icons.phone_outlined,
                              label: network.phoneNumber!,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMeta extends StatelessWidget {
  const _HeroMeta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsetsDirectional.fromSTEB(
      AppSpacing.sm,
      AppSpacing.xs,
      AppSpacing.sm,
      AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.085),
      borderRadius: AppRadius.fullRadius,
      border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white.withValues(alpha: 0.82)),
        SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: AppTypography.caption.copyWith(color: Colors.white),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}

class _NetworkProfilePanel extends StatelessWidget {
  const _NetworkProfilePanel({
    required this.network,
    required this.statusPresentation,
  });

  final PlatformNetworkDirectoryEntity network;
  final EnumPresentation statusPresentation;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ForuiCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _SectionIcon(icon: Icons.badge_outlined),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الملف التعريفي',
                        style: AppTypography.headlineSmall.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      Text(
                        'الهوية ومعلومات التواصل والموقع',
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _NetworkInfoField(
                  width: 210,
                  icon: Icons.person_outline_rounded,
                  label: 'مالك الشبكة',
                  value: network.holderName,
                ),
                _NetworkInfoField(
                  width: 210,
                  icon: Icons.phone_outlined,
                  label: 'رقم الهاتف',
                  value: network.phoneNumber,
                ),
                _NetworkInfoField(
                  width: 210,
                  icon: Icons.alternate_email_rounded,
                  label: 'البريد الإلكتروني',
                  value: network.email,
                ),
                _NetworkInfoField(
                  width: 210,
                  icon: Icons.location_on_outlined,
                  label: 'النطاق الجغرافي',
                  value: network.locationLabel,
                ),
                _NetworkInfoField(
                  width: 210,
                  icon: Icons.calendar_today_outlined,
                  label: 'تاريخ التسجيل',
                  value: network.createdAt,
                ),
                _NetworkInfoField(
                  width: 210,
                  icon: Icons.verified_outlined,
                  label: 'تاريخ الاعتماد',
                  value: network.approvedAt,
                ),
                _NetworkInfoField(
                  width: 210,
                  icon: Icons.event_busy_outlined,
                  label: 'تاريخ الرفض',
                  value: network.rejectedAt,
                ),
              ],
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
                      'الحالة الحالية',
                      style: AppTypography.bodyMedium.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  CustomStatusBadge.fromPresentation(
                    statusPresentation,
                    showDot: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NetworkInfoField extends StatelessWidget {
  const _NetworkInfoField({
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
        constraints: const BoxConstraints(minHeight: 88),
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
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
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

class _NetworkRelationshipsPanel extends StatelessWidget {
  const _NetworkRelationshipsPanel({
    required this.data,
    required this.callbacks,
  });

  final PlatformNetworkDirectoryViewData data;
  final PlatformNetworkDirectoryCallbacks callbacks;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ForuiCard(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _SectionIcon(icon: Icons.account_tree_outlined),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'نقاط البيع المرتبطة',
                        style: AppTypography.headlineSmall.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      Text(
                        'روابط الكيانات مستقلة عن عضويات المستخدمين',
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.09),
                    borderRadius: AppRadius.fullRadius,
                  ),
                  child: Text(
                    data.relationships.length.toString(),
                    style: AppTypography.labelMedium.copyWith(
                      color: colors.primary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.lg),
            if (data.isLoadingRelationships && data.relationships.isEmpty)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: ForuiCircularProgress()),
              )
            else if (data.detailErrorMessage != null &&
                data.relationships.isEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ForuiAlert(
                    variant: ForuiAlertVariant.destructive,
                    title: const Text('تعذر تحميل العلاقات'),
                    subtitle: Text(data.detailErrorMessage!),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: ForuiButton(
                      variant: ForuiButtonVariant.outline,
                      size: .sm,
                      onPress: data.isLoadingRelationships
                          ? null
                          : callbacks.onRetryRelationships,
                      child: const Text('إعادة تحميل العلاقات'),
                    ),
                  ),
                ],
              )
            else if (data.relationships.isEmpty)
              const ForuiAlert(
                title: Text('لا توجد نقاط بيع مرتبطة'),
                subtitle: Text(
                  'لم يُرجع الخادم أي علاقة نشطة أو محفوظة لهذه الشبكة.',
                ),
              )
            else
              Column(
                children: data.relationships
                    .map(
                      (relationship) => Padding(
                        padding: EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _RelationshipTile(
                          relationship: relationship,
                          selected:
                              relationship.id == data.selectedRelationship?.id,
                          onTap: () =>
                              callbacks.onSelectRelationship(relationship),
                        ),
                      ),
                    )
                    .toList(growable: false),
              ),
            if (data.relationshipsNextCursor != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: ForuiButton(
                  variant: ForuiButtonVariant.outline,
                  size: .sm,
                  onPress: data.isLoadingRelationships
                      ? null
                      : callbacks.onLoadMoreRelationships,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.expand_more_rounded, size: 16),
                      SizedBox(width: 5),
                      Text('تحميل علاقات إضافية'),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RelationshipTile extends StatelessWidget {
  const _RelationshipTile({
    required this.relationship,
    required this.selected,
    required this.onTap,
  });

  final PlatformNetworkRelationshipEntity relationship;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tone = relationship.isActive
        ? SemanticTone.success
        : SemanticTone.neutral;
    return Material(
      color: selected
          ? colors.primary.withValues(alpha: 0.07)
          : colors.surfaceContainerLow,
      borderRadius: AppRadius.lgRadius,
      child: InkWell(
        borderRadius: AppRadius.lgRadius,
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgRadius,
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadius.mdRadius,
                  border: Border.all(color: colors.outlineVariant),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.storefront_outlined,
                  color: colors.primary,
                  size: 20,
                ),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      relationship.posName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleSmall.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xxs),
                    Text(
                      relationship.locationLabel.isNotEmpty
                          ? relationship.locationLabel
                          : relationship.posUuid,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (relationship.posHolderName?.isNotEmpty == true) ...[
                      SizedBox(height: AppSpacing.xxs),
                      Text(
                        relationship.posHolderName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.sm),
              CustomStatusBadge(
                label: relationship.statusLabel,
                tone: tone,
                showDot: true,
                isCompact: true,
              ),
              SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionIcon extends StatelessWidget {
  const _SectionIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      gradient: AppGradients.accentSoft(context, context.colors.primary),
      borderRadius: AppRadius.mdRadius,
      border: Border.all(color: context.colors.primary.withValues(alpha: 0.17)),
    ),
    alignment: Alignment.center,
    child: Icon(icon, size: 19, color: context.colors.primary),
  );
}
