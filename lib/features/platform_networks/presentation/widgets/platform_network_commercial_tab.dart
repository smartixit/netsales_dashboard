import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';

class PlatformNetworkCommercialTab extends StatelessWidget {
  const PlatformNetworkCommercialTab({
    required this.controller,
    required this.onCreateSubscriptionRequested,
    required this.onApproveTrialRequested,
    super.key,
  });

  final PlatformNetworkCommercialController controller;
  final VoidCallback onCreateSubscriptionRequested;
  final ValueChanged<int> onApproveTrialRequested;

  @override
  Widget build(BuildContext context) => Obx(
    () => SingleChildScrollView(
      padding: const EdgeInsetsDirectional.only(top: 14, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (controller.isLoading.value)
            const Center(child: FCircularProgress()),
          if (controller.errorMessage.value != null)
            FAlert(
              variant: FAlertVariant.destructive,
              title: const Text('تعذر تحميل بيانات Billing'),
              subtitle: Text(controller.errorMessage.value!),
            ),
          if (controller.operationError.value != null)
            FAlert(
              variant: FAlertVariant.destructive,
              title: const Text('تعذر تنفيذ العملية'),
              subtitle: Text(controller.operationError.value!),
            ),
          if (controller.operationMessage.value != null)
            FAlert(
              title: const Text('تم تحديث الإعداد التجاري'),
              subtitle: Text(controller.operationMessage.value!),
            ),
          if (controller.accounts.isEmpty &&
              !controller.isLoading.value &&
              controller.canCreateAccount)
            FCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'إنشاء حساب الفوترة',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'اختر عملة الحساب. ستُطابق الأسعار المتاحة مع هذه العملة، ولا يحسب التطبيق أي مبالغ مالية.',
                    ),
                    const SizedBox(height: 12),
                    FSelect<int>(
                      control: FSelectControl<int>.lifted(
                        value: controller.selectedCurrencyId.value,
                        onChange: controller.selectCurrency,
                      ),
                      items: controller.currencyOptions,
                      label: const Text('عملة حساب الفوترة'),
                      hint: 'اختر العملة',
                    ),
                    const SizedBox(height: 12),
                    FButton(
                      onPress: controller.selectedCurrencyId.value == null ||
                              controller.isCreatingAccount.value
                          ? null
                          : controller.createAccount,
                      child: controller.isCreatingAccount.value
                          ? const FCircularProgress()
                          : const Text('إنشاء حساب الفوترة'),
                    ),
                  ],
                ),
              ),
            ),
          if (controller.accounts.isEmpty &&
              !controller.isLoading.value &&
              !controller.canCreateAccount)
            const FAlert(
              title: Text('لا يوجد حساب فوترة'),
              subtitle: Text(
                'لا يوجد حساب فوترة مرتبط بهذه الشبكة، ولا تملك صلاحية إنشائه.',
              ),
            ),
          if (controller.accounts.isNotEmpty) ...[
            FCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'حساب الفوترة',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    FSelect<int>(
                      control: FSelectControl<int>.lifted(
                        value: controller.selectedAccountId.value,
                        onChange: controller.selectAccount,
                      ),
                      items: controller.accountOptions,
                      label: const Text('الحساب والعملة'),
                      hint: 'اختر حساب الفوترة',
                    ),
                    if (controller.canCreateAccount) ...[
                      const SizedBox(height: 14),
                      FAccordion(
                        children: [
                          FAccordionItem(
                            title: const Text('إنشاء حساب بعملة أخرى'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                FSelect<int>(
                                  control: FSelectControl<int>.lifted(
                                    value: controller.selectedCurrencyId.value,
                                    onChange: controller.selectCurrency,
                                  ),
                                  items: controller.currencyOptions,
                                  label: const Text('العملة الجديدة'),
                                  hint: 'اختر العملة',
                                ),
                                const SizedBox(height: 10),
                                FButton(
                                  variant: FButtonVariant.outline,
                                  onPress: controller.selectedCurrencyId.value ==
                                              null ||
                                          controller.isCreatingAccount.value
                                      ? null
                                      : controller.createAccount,
                                  child: const Text('إنشاء الحساب'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (controller.selectedAccount.value != null) ...[
              const SizedBox(height: 12),
              FCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'الخطة والسعر',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      if (controller.availablePlans.isEmpty)
                        const FAlert(
                          title: Text('لا توجد خطة منشورة متاحة'),
                          subtitle: Text(
                            'لا توجد خطة بإصدار منشور وسعر نشط يطابق عملة حساب الفوترة.',
                          ),
                        ),
                      if (controller.availablePlans.isNotEmpty)
                        FSelect<int>(
                          control: FSelectControl<int>.lifted(
                            value: controller.selectedPlanId.value,
                            onChange: controller.selectPlan,
                          ),
                          items: controller.planOptions,
                          label: const Text('الخطة المنشورة'),
                          hint: 'اختر الخطة',
                        ),
                      if (controller.selectedPlan.value != null) ...[
                        const SizedBox(height: 10),
                        FSelect<int>(
                          control: FSelectControl<int>.lifted(
                            value: controller.selectedPriceId.value,
                            onChange: controller.selectPrice,
                          ),
                          items: controller.priceOptions,
                          label: const Text('السعر ودورة الفوترة'),
                          hint: 'اختر السعر',
                        ),
                      ],
                      if (controller.isPreviewing.value) ...[
                        const SizedBox(height: 14),
                        const Center(child: FCircularProgress()),
                        const Text(
                          'يتم التحقق من أهلية التجربة وجاهزية الشراء من الخادم.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
          if (controller.trialPreview.value != null) ...[
            const SizedBox(height: 12),
            FCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'معاينة نتيجة الاشتراك',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    FAlert(
                      title: Text(
                        controller.trialPreview.value!.purchaseReady
                            ? 'الاشتراك جاهز للإنشاء'
                            : 'لا يمكن إنشاء الاشتراك الآن',
                      ),
                      subtitle: Text(
                        controller.trialPreview.value!.trialEligible
                            ? 'توجد سياسة تجربة مؤهلة. سيطبق محرك Billing مدتها وشروط بدايتها وموافقتها تلقائيًا.'
                            : 'لن تُطبق تجربة على هذا السعر؛ سيُنشئ محرك Billing الاشتراك والفاتورة وفق قواعد الشراء.',
                      ),
                      variant: controller.trialPreview.value!.purchaseReady
                          ? FAlertVariant.primary
                          : FAlertVariant.destructive,
                    ),
                    FItemGroup(
                      children: [
                        FItem(
                          title: const Text('قيمة السعر'),
                          subtitle: Text(
                            '${controller.selectedPrice.value?.unitAmount ?? '—'} ${controller.trialPreview.value!.currencyCode}',
                          ),
                        ),
                        FItem(
                          title: const Text('رسوم التأسيس'),
                          subtitle: Text(
                            '${controller.selectedPrice.value?.setupFee ?? '—'} ${controller.trialPreview.value!.currencyCode}',
                          ),
                        ),
                        FItem(
                          title: const Text('أهلية التجربة'),
                          subtitle: Text(controller.trialEligibilityLabel),
                        ),
                        if (controller.trialPreview.value!.trialEligible)
                          FItem(
                            title: const Text('مدة التجربة'),
                            subtitle: Text(controller.trialDurationLabel),
                          ),
                        if (controller.trialPreview.value!.trialEligible)
                          FItem(
                            title: const Text('موعد بدء التجربة'),
                            subtitle: Text(controller.trialStartTriggerLabel),
                          ),
                        if (controller.trialPreview.value!.trialEligible)
                          FItem(
                            title: const Text('الموافقة اليدوية'),
                            subtitle: Text(
                              controller.trialPreview.value!.trialPolicy!
                                      .requiresManualApproval
                                  ? 'تتطلب موافقة مسؤول المنصة بعد إنشاء الاشتراك.'
                                  : 'لا تتطلب موافقة يدوية وفق السياسة المنشورة.',
                            ),
                          ),
                      ],
                    ),
                    if (controller.trialPreview.value!.trialEligible)
                      FAccordion(
                        children: [
                          FAccordionItem(
                            title: const Text('تفاصيل سياسة نهاية التجربة'),
                            child: Text(controller.trialEndBehaviorLabel),
                          ),
                        ],
                      ),
                    if (controller.purchaseBlockerLabels.isNotEmpty)
                      ...controller.purchaseBlockerLabels.map(
                        (blocker) => Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: FAlert(
                            variant: FAlertVariant.destructive,
                            title: Text(blocker),
                          ),
                        ),
                      ),
                    if (controller.trialPreview.value!.purchaseReady &&
                        controller.canCreateSubscription) ...[
                      const SizedBox(height: 14),
                      FButton(
                        onPress: controller.isPurchasing.value
                            ? null
                            : onCreateSubscriptionRequested,
                        child: controller.isPurchasing.value
                            ? const FCircularProgress()
                            : const Text('مراجعة وتأكيد إنشاء الاشتراك'),
                      ),
                    ],
                    if (controller.trialPreview.value!.purchaseReady &&
                        !controller.canCreateSubscription)
                      const FAlert(
                        title: Text('صلاحية إنشاء الاشتراك غير متاحة'),
                        subtitle: Text(
                          'يمكنك مراجعة بيانات الخطة والسعر، لكن حسابك لا يملك صلاحية تنفيذ الشراء.',
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          if (controller.subscriptions.isNotEmpty) ...[
            const SizedBox(height: 12),
            FCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'اشتراكات الشبكة',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    FItemGroup(
                      children: controller.subscriptions
                          .map(
                            (subscription) => FItem(
                              title: Text(subscription.planName),
                              subtitle: Text(
                                '${subscription.statusLabel} · ${subscription.currencyCode}',
                              ),
                              details: Text(
                                subscription.trialEnd == null
                                    ? 'نهاية الفترة: ${subscription.currentPeriodEnd ?? '—'}'
                                    : 'نهاية التجربة: ${subscription.trialEnd}',
                              ),
                            ),
                          )
                          .toList(growable: false),
                    ),
                    if (controller.pendingTrialApprovals.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const Text(
                        'طلبات تجربة تنتظر الموافقة',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      ...controller.pendingTrialApprovals.map(
                        (subscription) => Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(subscription.planName),
                                    Text(
                                      controller.trialRedemptionStatusLabel(
                                        subscription,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (controller.canApproveTrial)
                                FButton(
                                  size: FButtonSize.sm,
                                  onPress: controller.isApprovingTrial.value
                                      ? null
                                      : () => onApproveTrialRequested(
                                          subscription.id,
                                        ),
                                  child: const Text('مراجعة الموافقة'),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          if (controller.purchaseResult.value != null) ...[
            const SizedBox(height: 12),
            FCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'نتيجة العملية',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    FBadge(
                      child: Text(
                        controller.purchaseResult.value!.subscription.statusLabel,
                      ),
                    ),
                    FItemGroup(
                      children: [
                        FItem(
                          title: const Text('الاشتراك'),
                          subtitle: Text(
                            '#${controller.purchaseResult.value!.subscription.id}',
                          ),
                        ),
                        FItem(
                          title: const Text('الخطة'),
                          subtitle: Text(
                            controller.purchaseResult.value!.subscription.planName,
                          ),
                        ),
                        if (controller.purchaseResult.value!.subscription.trialStart != null)
                          FItem(
                            title: const Text('بداية التجربة'),
                            subtitle: Text(
                              controller.purchaseResult.value!.subscription.trialStart!,
                            ),
                          ),
                        if (controller.purchaseResult.value!.subscription.trialEnd != null)
                          FItem(
                            title: const Text('نهاية التجربة'),
                            subtitle: Text(
                              controller.purchaseResult.value!.subscription.trialEnd!,
                            ),
                          ),
                      ],
                    ),
                    if (controller.purchaseResult.value!.invoice != null)
                      FAlert(
                        title: Text(
                          'صدرت الفاتورة ${controller.purchaseResult.value!.invoice!.number}',
                        ),
                        subtitle: Text(
                          'الحالة: ${controller.purchaseResult.value!.invoice!.statusLabel} · الإجمالي: ${controller.purchaseResult.value!.invoice!.total} ${controller.purchaseResult.value!.invoice!.currencyCode} · المتبقي: ${controller.purchaseResult.value!.invoice!.remaining} ${controller.purchaseResult.value!.invoice!.currencyCode}',
                        ),
                      ),
                    if (controller.purchaseResult.value!.subscription.trialRedemptionStatus ==
                        'RESERVED')
                      const FAlert(
                        title: Text('التجربة محجوزة'),
                        subtitle: Text(
                          'تم اعتماد حجز التجربة، لكن احتساب مدتها ينتظر أول تفعيل فعلي للخدمة.',
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
