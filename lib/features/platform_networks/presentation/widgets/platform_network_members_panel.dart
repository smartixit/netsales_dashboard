import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/constants/app_radius.dart';
import 'package:netsales_dashboard/core/constants/app_spacing.dart';
import 'package:netsales_dashboard/core/enums/membership_status.dart';
import 'package:netsales_dashboard/core/enums/user_status.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/core/themes/app_colors.dart';
import 'package:netsales_dashboard/core/themes/app_elevation.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_member_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/controllers/platform_network_member_security_controller.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/widgets/platform_network_member_security_dialog.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_callbacks.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_view_data.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';
import 'package:netsales_dashboard/widgets/feedback/custom_state_view.dart';
import 'package:netsales_dashboard/widgets/images/custom_cached_image.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';

class PlatformNetworkMembersPanel extends StatelessWidget {
  const PlatformNetworkMembersPanel({
    required this.data,
    required this.callbacks,
    required this.securityController,
    super.key,
  });

  final PlatformNetworkDirectoryViewData data;
  final PlatformNetworkDirectoryCallbacks callbacks;
  final PlatformNetworkMemberSecurityController securityController;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.xlRadius,
        border: Border.all(color: colors.outlineVariant),
        boxShadow: AppElevation.level2(context),
      ),
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colors.primary, colors.secondary],
                  ),
                  borderRadius: AppRadius.mdRadius,
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.groups_2_outlined,
                    color: Colors.white, size: 21),
              ),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('مستخدمو الشبكة',
                        style: AppTypography.headlineSmall.copyWith(
                          color: colors.onSurface,
                        )),
                    Text(
                      'إدارة العضويات والأدوار والوصول التشغيلي بشكل مستقل عن مالك الشبكة.',
                      style: AppTypography.caption.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (data.canAddNetworkMembers)
                ForuiButton(
                  onPress: data.isProcessingManagement ||
                          data.isLoadingMemberRoles
                      ? null
                      : () => _addMember(context),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.person_add_alt_1_rounded, size: 17),
                      SizedBox(width: 7),
                      Text('إضافة مستخدم'),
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
              _MemberMetric(label: 'إجمالي الأعضاء', value: data.membersTotal),
              _MemberMetric(label: 'نشطون', value: data.membersActive),
              _MemberMetric(label: 'معلّقون', value: data.membersSuspended),
              _MemberMetric(label: 'دعوات', value: data.membersInvited),
            ],
          ),
          SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final searchField = ForuiTextFormField(
                control: ForuiTextFieldControl.lifted(
                  value: TextEditingValue(
                    text: data.membersSearch,
                    selection: TextSelection.collapsed(
                      offset: data.membersSearch.length,
                    ),
                  ),
                  onChange: (value) =>
                      callbacks.onMembersSearchChanged(value.text),
                ),
                hint: 'الاسم أو رقم الهاتف أو البريد الإلكتروني',
              );

              final refreshAction = Tooltip(
                message: 'تحديث العضويات',
                child: ForuiButton(
                  size: .sm,
                  variant: ForuiButtonVariant.outline,
                  onPress: data.isLoadingMembers
                      ? null
                      : callbacks.onMembersRefresh,
                  child: const Icon(Icons.refresh_rounded, size: 17),
                ),
              );

              final statusFilters = _MemberStatusFilters(
                selected: data.membersStatusFilter,
                onChanged: callbacks.onMembersStatusChanged,
                scrollController: data.membersStatusScrollController,
              );

              if (constraints.maxWidth >= 980) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 4, child: searchField),
                    SizedBox(width: AppSpacing.md),
                    Expanded(flex: 6, child: statusFilters),
                    SizedBox(width: AppSpacing.sm),
                    if (data.isLoadingMembers)
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          end: AppSpacing.xs,
                        ),
                        child: const SizedBox.square(
                          dimension: 18,
                          child: ForuiCircularProgress(),
                        ),
                      ),
                    refreshAction,
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: searchField),
                      SizedBox(width: AppSpacing.sm),
                      if (data.isLoadingMembers) ...[
                        const SizedBox.square(
                          dimension: 18,
                          child: ForuiCircularProgress(),
                        ),
                        SizedBox(width: AppSpacing.xs),
                      ],
                      refreshAction,
                    ],
                  ),
                  SizedBox(height: AppSpacing.sm),
                  statusFilters,
                ],
              );
            },
          ),
          if (data.membersOperationMessage != null) ...[
            SizedBox(height: AppSpacing.md),
            ForuiAlert(
              title: const Text('تم تنفيذ العملية'),
              subtitle: Text(data.membersOperationMessage!),
            ),
          ],
          if (data.membersOperationError != null) ...[
            SizedBox(height: AppSpacing.md),
            ForuiAlert(
              variant: ForuiAlertVariant.destructive,
              title: const Text('تعذر تنفيذ العملية'),
              subtitle: Text(data.membersOperationError!),
            ),
          ],
          if (data.membersErrorMessage != null) ...[
            SizedBox(height: AppSpacing.md),
            ForuiAlert(
              variant: ForuiAlertVariant.destructive,
              title: const Text('تعذر تحميل الأعضاء'),
              subtitle: Text(data.membersErrorMessage!),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ForuiButton(
                size: .sm,
                variant: ForuiButtonVariant.outline,
                onPress: callbacks.onMembersRetry,
                child: const Text('إعادة المحاولة'),
              ),
            ),
          ] else if (data.isLoadingMembers) ...[
            SizedBox(height: AppSpacing.md),
            const CustomStateView.loading(
              title: 'جارٍ تحديث أعضاء الشبكة…',
              subtitle: 'نحدّث العضويات والأدوار وفق معايير البحث الحالية.',
              presentation: CustomStatePresentation.skeletonOnly,
              showLoadingSkeleton: true,
              skeleton: CustomStateSkeleton(
                layout: CustomStateSkeletonLayout.list,
                itemCount: 5,
                cardHeight: 76,
                hasLeading: true,
                hasTrailing: true,
              ),
            ),
          ] else if (data.members.isEmpty) ...[
            SizedBox(height: AppSpacing.md),
            const ForuiAlert(
              title: Text('لا توجد عضويات مطابقة'),
              subtitle: Text('يمكن إضافة مستخدم جديد أو تعديل معايير البحث.'),
            ),
          ] else ...[
            SizedBox(height: AppSpacing.md),
            ...data.members.map(
              (member) => Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.sm),
                child: _MemberRow(
                  member: member,
                  data: data,
                  onChangeRole: () => _changeRole(context, member),
                  onChangeStatus: (status) =>
                      _changeStatus(context, member, status),
                  onRemove: () => _remove(context, member),
                  onManageSecurity: data.canViewMemberSecurity
                      ? () => _openSecurityProfile(context, member)
                      : null,
                ),
              ),
            ),
          ],
          if (data.membersPreviousCursor != null ||
              data.membersNextCursor != null) ...[
            SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ForuiButton(
                  size: .sm,
                  variant: ForuiButtonVariant.outline,
                  onPress: data.isLoadingMembers ||
                          data.membersPreviousCursor == null
                      ? null
                      : callbacks.onMembersPreviousPage,
                  child: const Text('السابق'),
                ),
                SizedBox(width: AppSpacing.sm),
                ForuiButton(
                  size: .sm,
                  variant: ForuiButtonVariant.outline,
                  onPress: data.isLoadingMembers ||
                          data.membersNextCursor == null
                      ? null
                      : callbacks.onMembersNextPage,
                  child: const Text('التالي'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openSecurityProfile(
    BuildContext context,
    PlatformNetworkMemberEntity member,
  ) async {
    await securityController.load(member);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => PlatformNetworkMemberSecurityDialog(
        controller: securityController,
        member: member,
        onRefreshMembers: callbacks.onMembersRefresh,
      ),
    );
  }

  Future<void> _addMember(BuildContext context) async {
    final phone = TextEditingController();
    int? selectedRole;
    final result = await showDialog<(String, int)>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => _ManagementDialog(
          title: 'إضافة مستخدم إلى الشبكة',
          description:
              'أدخل رقم الهاتف واختر دوراً تشغيلياً مسموحاً به لهذه الشبكة.',
          confirmLabel: 'إضافة العضوية',
          onCancel: () => Navigator.of(dialogContext).pop(),
          onConfirm: () {
            if (phone.text.trim().isNotEmpty && selectedRole != null) {
              Navigator.of(dialogContext)
                  .pop((phone.text.trim(), selectedRole!));
            }
          },
          children: [
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'رقم الهاتف المسجل للمستخدم',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: AppSpacing.md),
            ...data.assignableRoles.map(
              (role) => Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.xs),
                child: ForuiButton(
                  size: .sm,
                  variant: selectedRole == role.id
                      ? ForuiButtonVariant.primary
                      : ForuiButtonVariant.outline,
                  onPress: () => setState(() => selectedRole = role.id),
                  child: Row(
                    children: [
                      Icon(
                        selectedRole == role.id
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        size: 16,
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Text(role.name),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    phone.dispose();
    if (context.mounted && result != null) {
      callbacks.onAddMember(result.$1, result.$2, 'ACTIVE');
    }
  }

  Future<void> _changeRole(
    BuildContext context,
    PlatformNetworkMemberEntity member,
  ) async {
    int? selectedRole = member.roleId;
    final reason = TextEditingController();
    final result = await showDialog<(int, String)>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => _ManagementDialog(
          title: 'تغيير دور المستخدم',
          description: 'سيُسجل تغيير الدور في سجل تدقيق عضويات الشبكة.',
          confirmLabel: 'حفظ الدور',
          onCancel: () => Navigator.of(dialogContext).pop(),
          onConfirm: () {
            if (selectedRole != null && reason.text.trim().length >= 3) {
              Navigator.of(dialogContext)
                  .pop((selectedRole!, reason.text.trim()));
            }
          },
          children: [
            ...data.assignableRoles.map(
              (role) => Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.xs),
                child: ForuiButton(
                  size: .sm,
                  variant: selectedRole == role.id
                      ? ForuiButtonVariant.primary
                      : ForuiButtonVariant.outline,
                  onPress: () => setState(() => selectedRole = role.id),
                  child: Row(
                    children: [
                      Icon(
                        selectedRole == role.id
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        size: 16,
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Text(role.name),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            TextField(
              controller: reason,
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'سبب تغيير الدور',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
    reason.dispose();
    if (context.mounted && result != null) {
      callbacks.onChangeMemberRole(member, result.$1, result.$2);
    }
  }

  Future<void> _changeStatus(
    BuildContext context,
    PlatformNetworkMemberEntity member,
    String status,
  ) async {
    final reason = await _requestReason(context, 'سبب تغيير حالة العضوية');
    if (context.mounted && reason != null) {
      callbacks.onChangeMemberStatus(member, status, reason);
    }
  }

  Future<void> _remove(
    BuildContext context,
    PlatformNetworkMemberEntity member,
  ) async {
    final reason = await _requestReason(context, 'سبب إنهاء العضوية');
    if (context.mounted && reason != null) {
      callbacks.onRemoveMember(member, reason);
    }
  }

  Future<String?> _requestReason(BuildContext context, String title) async {
    final reason = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _ManagementDialog(
        title: title,
        description: 'يُحفظ السبب ضمن سجل التدقيق ولا يمكن تركه فارغاً.',
        confirmLabel: 'تأكيد',
        onCancel: () => Navigator.of(dialogContext).pop(),
        onConfirm: () {
          if (reason.text.trim().length >= 3) {
            Navigator.of(dialogContext).pop(reason.text.trim());
          }
        },
        children: [
          TextField(
            controller: reason,
            minLines: 2,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'السبب (3 أحرف على الأقل)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
    reason.dispose();
    return result;
  }
}

class _MemberStatusFilters extends StatelessWidget {
  const _MemberStatusFilters({
    required this.selected,
    required this.onChanged,
    required this.scrollController,
  });

  final String? selected;
  final ValueChanged<String?> onChanged;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    const filters = <({String? value, String label})>[
      (value: null, label: 'كل العضويات'),
      (value: 'ACTIVE', label: 'نشطة'),
      (value: 'SUSPENDED', label: 'معلّقة'),
      (value: 'INVITED', label: 'مدعوة'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'حالة العضوية',
          style: AppTypography.labelSmall.copyWith(
            color: context.colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        Scrollbar(
          controller: scrollController,
          thumbVisibility: true,
          trackVisibility: true,
          interactive: true,
          thickness: 4,
          radius: const Radius.circular(8),
          child: SingleChildScrollView(
            controller: scrollController,
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final filter in filters)
                Padding(
                  padding: EdgeInsetsDirectional.only(end: AppSpacing.xs),
                  child: ForuiButton(
                    size: .sm,
                    variant: selected == filter.value
                        ? ForuiButtonVariant.primary
                        : ForuiButtonVariant.outline,
                    onPress: () => onChanged(filter.value),
                    child: Text(filter.label),
                  ),
                ),
            ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.member,
    required this.data,
    required this.onChangeRole,
    required this.onChangeStatus,
    required this.onRemove,
    required this.onManageSecurity,
  });

  final PlatformNetworkMemberEntity member;
  final PlatformNetworkDirectoryViewData data;
  final VoidCallback onChangeRole;
  final ValueChanged<String> onChangeStatus;
  final VoidCallback onRemove;
  final VoidCallback? onManageSecurity;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final status = MembershipStatus.fromWire(member.status);
    final presentation = EnumPresentationRegistry.resolveMembershipStatus(
      status,
      serverLabel: member.statusLabel,
    );
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          ClipOval(
            child: CustomCachedImage(
              url: member.userProfileLogo,
              width: 42,
              height: 42,
              fit: BoxFit.cover,
              fallbackText: member.userName.isEmpty
                  ? '?'
                  : member.userName.substring(0, 1),
              fallbackTextStyle: AppTypography.titleSmall.copyWith(
                color: colors.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(member.userName,
                        style: AppTypography.titleSmall.copyWith(
                          color: colors.onSurface,
                        )),
                    if (member.isOwner)
                      const Chip(
                        label: Text('مالك الشبكة'),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
                SizedBox(height: AppSpacing.xxs),
                Text(
                  '${member.phoneNumber}  •  ${member.roleName}',
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (member.email?.isNotEmpty == true)
                  Text(
                    member.email!,
                    style: AppTypography.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CustomStatusBadge.fromPresentation(
                presentation,
                isCompact: true,
                showDot: true,
              ),
              SizedBox(height: AppSpacing.xxs),
              Text(
                'حساب المستخدم',
                style: AppTypography.caption.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              CustomStatusBadge.fromPresentation(
                EnumPresentationRegistry.resolveUserStatus(
                  UserStatus.fromWire(member.userStatus),
                ),
                isCompact: true,
              ),
            ],
          ),
          if (!data.isProcessingManagement &&
              (!member.isOwner || onManageSecurity != null))
            PopupMenuButton<String>(
              tooltip: 'إجراءات العضوية',
              onSelected: (value) {
                switch (value) {
                  case 'role':
                    onChangeRole();
                    break;
                  case 'suspend':
                    onChangeStatus('SUSPENDED');
                    break;
                  case 'activate':
                    onChangeStatus('ACTIVE');
                    break;
                  case 'remove':
                    onRemove();
                    break;
                  case 'security':
                    onManageSecurity?.call();
                    break;
                }
              },
              itemBuilder: (context) => [
                if (onManageSecurity != null)
                  const PopupMenuItem(
                    value: 'security',
                    child: Text('الجلسات والأجهزة والحظر الأمني'),
                  ),
                if (!member.isOwner && data.canChangeMemberRoles)
                  const PopupMenuItem(
                    value: 'role',
                    child: Text('تغيير الدور'),
                  ),
                if (!member.isOwner && data.canChangeMemberStatus &&
                    member.status != 'SUSPENDED')
                  const PopupMenuItem(
                    value: 'suspend',
                    child: Text('تعليق العضوية'),
                  ),
                if (!member.isOwner && data.canChangeMemberStatus &&
                    member.status == 'SUSPENDED')
                  const PopupMenuItem(
                    value: 'activate',
                    child: Text('إعادة تفعيل العضوية'),
                  ),
                if (!member.isOwner && data.canRemoveNetworkMembers)
                  const PopupMenuItem(
                    value: 'remove',
                    child: Text('إنهاء العضوية'),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _MemberMetric extends StatelessWidget {
  const _MemberMetric({required this.label, required this.value});
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadius.mdRadius,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$value',
              style: AppTypography.titleLarge.copyWith(
                color: colors.primary,
              )),
          Text(label,
              style: AppTypography.caption.copyWith(
                color: colors.onSurfaceVariant,
              )),
        ],
      ),
    );
  }
}

class _ManagementDialog extends StatelessWidget {
  const _ManagementDialog({
    required this.title,
    required this.description,
    required this.children,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
  });

  final String title;
  final String description;
  final List<Widget> children;
  final String confirmLabel;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520),
        padding: EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.xlRadius,
          border: Border.all(color: colors.outlineVariant),
          boxShadow: AppElevation.level3(context),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title,
                style: AppTypography.titleLarge.copyWith(
                  color: colors.onSurface,
                )),
            SizedBox(height: AppSpacing.xs),
            Text(description,
                style: AppTypography.bodySmall.copyWith(
                  color: colors.onSurfaceVariant,
                )),
            SizedBox(height: AppSpacing.lg),
            ...children,
            SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: ForuiButton(
                    variant: ForuiButtonVariant.outline,
                    onPress: onCancel,
                    child: const Text('إلغاء'),
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ForuiButton(
                    onPress: onConfirm,
                    child: Text(confirmLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
