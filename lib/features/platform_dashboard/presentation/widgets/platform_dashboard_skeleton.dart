import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/feedback/custom_state_view.dart';

class PlatformDashboardSkeleton extends StatelessWidget {
  const PlatformDashboardSkeleton({super.key});
  @override
  Widget build(BuildContext context) => const CustomStateView.loading(
    title: 'جارٍ تجهيز لوحة المنصة',
    subtitle: 'نحمّل المؤشرات والاتجاهات وفق صلاحيات حسابك.',
    presentation: CustomStatePresentation.skeletonOnly,
    skeleton: CustomStateSkeleton(
      layout: CustomStateSkeletonLayout.grid,
      itemCount: 8,
      maxColumns: 4,
      minItemWidth: 220,
      cardHeight: 138,
      spacing: 16,
    ),
  );
}
