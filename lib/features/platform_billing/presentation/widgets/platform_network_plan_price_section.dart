import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:get/get.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';

class PlatformNetworkPlanPriceSection extends StatelessWidget {
  const PlatformNetworkPlanPriceSection({
    required this.controller,
    super.key,
  });

  final PlatformNetworkCommercialController controller;

  @override
  Widget build(BuildContext context) => Obx(
    () => ForuiCard(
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
              const ForuiAlert(
                title: Text('لا توجد خطة منشورة متاحة'),
                subtitle: Text(
                  'لا توجد خطة بإصدار منشور وسعر نشط يطابق عملة حساب الفوترة.',
                ),
              ),
            if (controller.availablePlans.isNotEmpty)
              ForuiSelect<int>(
                control: ForuiSelectControl<int>.lifted(
                  value: controller.selectedPlanId.value,
                  onChange: controller.selectPlan,
                ),
                enabled: !controller.isPurchasing.value,
                items: controller.planOptions,
                label: const Text('الخطة المنشورة'),
                hint: 'اختر الخطة',
              ),
            if (controller.selectedPlan.value != null) ...[
              const SizedBox(height: 10),
              ForuiSelect<int>(
                control: ForuiSelectControl<int>.lifted(
                  value: controller.selectedPriceId.value,
                  onChange: controller.selectPrice,
                ),
                enabled: !controller.isPurchasing.value,
                items: controller.priceOptions,
                label: const Text('السعر ودورة الفوترة'),
                hint: 'اختر السعر',
              ),
            ],
            if (controller.isPreviewing.value) ...[
              const SizedBox(height: 14),
              const Center(child: ForuiCircularProgress()),
              const Text(
                'يتم التحقق من أهلية التجربة وجاهزية الشراء من الخادم.',
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
