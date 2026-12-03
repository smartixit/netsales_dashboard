import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_record_entity.dart';

class PlatformBillingRecordsPageEntity {
  const PlatformBillingRecordsPageEntity({
    required this.items,
    required this.nextCursor,
    required this.previousCursor,
  });

  final List<PlatformBillingRecordEntity> items;
  final String? nextCursor;
  final String? previousCursor;
}
