import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_record_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/entities/platform_billing_records_page_entity.dart';
import 'package:netsales_dashboard/features/platform_billing/domain/repositories/platform_billing_repository.dart';

class GetNetworkFinancialRecordsUseCase {
  const GetNetworkFinancialRecordsUseCase(this._repository);

  final PlatformBillingRepository _repository;

  Future<PlatformBillingRecordsPageEntity> execute({
    required int networkId,
    required PlatformBillingRecordType type,
    String? cursor,
    String? search,
    String? status,
  }) {
    return _repository.getNetworkFinancialRecords(
      networkId: networkId,
      type: type,
      cursor: cursor,
      search: search,
      status: status,
    );
  }
}
