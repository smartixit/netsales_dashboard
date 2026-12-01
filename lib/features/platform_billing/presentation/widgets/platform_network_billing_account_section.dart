import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';

class PlatformNetworkBillingAccountSection extends StatelessWidget {
  const PlatformNetworkBillingAccountSection({
    required this.controller,
    super.key,
  });

  final PlatformNetworkCommercialController controller;

  @override
  Widget build(BuildContext context) => Obx(() {
    if (controller.accounts.isEmpty && !controller.isLoading.value) {
      return controller.canCreateAccount
          ? FCard(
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
                      enabled: !controller.isCreatingAccount.value,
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
            )
          : const FAlert(
              title: Text('لا يوجد حساب فوترة'),
              subtitle: Text(
                'لا يوجد حساب فوترة مرتبط بهذه الشبكة، ولا تملك صلاحية إنشائه.',
              ),
            );
    }

    if (controller.accounts.isEmpty) return const SizedBox.shrink();

    return FCard(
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
              enabled: !controller.isCreatingAccount.value &&
                  !controller.isPurchasing.value,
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
                          enabled: !controller.isCreatingAccount.value,
                          items: controller.currencyOptions,
                          label: const Text('العملة الجديدة'),
                          hint: 'اختر العملة',
                        ),
                        const SizedBox(height: 10),
                        FButton(
                          variant: FButtonVariant.outline,
                          onPress: controller.selectedCurrencyId.value == null ||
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
    );
  });
}
