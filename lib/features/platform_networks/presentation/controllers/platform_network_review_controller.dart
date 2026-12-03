import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import 'package:netsales_dashboard/core/exceptions/app_exception.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/core/constants/app_permissions.dart';
import 'package:netsales_dashboard/core/services/permission_service.dart';
import 'package:netsales_dashboard/core/themes/app_motion.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_grid_query.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_grid_query_mapper.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/adapters/platform_network_review_grid_source.dart';
import 'package:netsales_dashboard/features/platform_billing/presentation/controllers/platform_network_commercial_controller.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/approve_platform_network_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_pending_networks_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/get_platform_network_review_use_case.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/usecases/reject_platform_network_use_case.dart';

class PlatformNetworkReviewController extends GetxController {
  PlatformNetworkReviewController(
    this._getPendingNetworks,
    this._getNetwork,
    this._approveNetwork,
    this._rejectNetwork,
    this.commercialController,
  );

  final GetPendingNetworksUseCase _getPendingNetworks;
  final GetPlatformNetworkReviewUseCase _getNetwork;
  final ApprovePlatformNetworkUseCase _approveNetwork;
  final RejectPlatformNetworkUseCase _rejectNetwork;
  final PermissionService _permissions = PermissionService.to;
  final PlatformNetworkCommercialController commercialController;

  final RxList<PlatformNetworkReviewEntity> pendingNetworks =
      <PlatformNetworkReviewEntity>[].obs;
  final Rxn<PlatformNetworkReviewEntity> selectedNetwork =
      Rxn<PlatformNetworkReviewEntity>();
  final RxnString nextCursor = RxnString();
  final RxnString previousCursor = RxnString();
  final RxnString errorMessage = RxnString();
  final RxnString operationMessage = RxnString();
  final RxnString operationError = RxnString();
  final RxBool isQueueLoading = false.obs;
  final RxBool isDetailLoading = false.obs;
  final RxBool isProcessing = false.obs;
  final RxBool isNavigatingCursor = false.obs;
  final RxBool hasLoadedQueue = false.obs;
  final TextEditingController rejectionReasonController =
      TextEditingController();
  final RxString rejectionReason = ''.obs;
  final RxString searchQuery = ''.obs;
  final TextEditingController searchController = TextEditingController();
  final List<PlatformNetworkGridFilter> _columnFilters = [];
  final List<PlatformNetworkGridSort> _sorts = [];
  late final Worker _searchWorker;

  late final PlatformNetworkReviewGridSource gridSource =
      PlatformNetworkReviewGridSource();

  int _queueGeneration = 0;
  int _detailGeneration = 0;
  String? _currentCursor;

  bool get canView => _permissions.canPlatform(AppPermissions.networksView);
  bool get canApprove => _permissions.canPlatform(AppPermissions.networksApprove);
  bool get canReject => _permissions.canPlatform(AppPermissions.networksReject);
  bool get canViewBilling => _permissions.canPlatform(AppPermissions.billingView);
  bool get canSubmitRejection =>
      canReject &&
      selectedNetwork.value?.status == NetworkStatus.pending &&
      rejectionReason.value.trim().length >= 3 &&
      rejectionReason.value.trim().length <= 255 &&
      !isProcessing.value;

  void updateRejectionReason(String value) {
    rejectionReason.value = value;
  }

  @override
  void onInit() {
    super.onInit();
    _searchWorker = debounce<String>(
      searchQuery,
      (_) {
        _currentCursor = null;
        loadPendingNetworks();
      },
      time: AppMotion.searchDebounce,
    );
  }

  void updateSearchQuery(String value) {
    if (searchQuery.value == value) return;
    searchQuery.value = value;
    if (searchController.text != value) {
      searchController.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
    }
    errorMessage.value = null;
    _currentCursor = null;
    nextCursor.value = null;
    previousCursor.value = null;
    isQueueLoading.value = true;
  }

  void onGridSortRequested(
    SortColumnDetails? next,
    SortColumnDetails? previous,
  ) {
    final updatedSorts = PlatformNetworkGridQueryMapper.updateSorts(
      current: _sorts,
      next: next,
      previous: previous,
    );
    _sorts
      ..clear()
      ..addAll(updatedSorts);
    _reloadQueueFromFirstPage();
  }

  void onGridFilterRequested(DataGridFilterChangeDetails details) {
    final updatedFilters =
        PlatformNetworkGridQueryMapper.replaceColumnFilters(
          current: _columnFilters,
          details: details,
        );
    _columnFilters
      ..clear()
      ..addAll(updatedFilters);
    _reloadQueueFromFirstPage();
  }

  void _reloadQueueFromFirstPage() {
    _currentCursor = null;
    nextCursor.value = null;
    previousCursor.value = null;
    isQueueLoading.value = true;
    errorMessage.value = null;
    _queueGeneration++;
    unawaited(loadPendingNetworks());
  }

  void toggleGridColumnVisibility(String name) {
    final columns = gridSource.columns;
    final index = columns.indexWhere((column) => column.name == name);
    if (index < 0 || name == 'network') return;

    final target = columns[index];
    final visibleCount = columns.where((column) => column.visible).length;
    if (target.visible && visibleCount <= 1) return;

    gridSource.updateColumns([
      for (final column in columns)
        if (column.name == name)
          column.copyWith(visible: !column.visible)
        else
          column,
    ]);
    gridSource.commitColumnLayout();
  }

  void commitGridColumnLayout() => gridSource.commitColumnLayout();

  Future<void> loadPendingNetworks({String? cursor}) async {
    if (!canView) {
      errorMessage.value = 'لا تملك صلاحية عرض طلبات الشبكات.';
      return;
    }

    final generation = ++_queueGeneration;
    isQueueLoading.value = true;
    errorMessage.value = null;

    try {
      final page = await _getPendingNetworks.execute(
        cursor: cursor,
        search: searchQuery.value.trim().isEmpty ? null : searchQuery.value.trim(),
        columnFilters: List.unmodifiable(_columnFilters),
        sorts: List.unmodifiable(_sorts),
      );
      if (isClosed || generation != _queueGeneration) return;

      pendingNetworks.assignAll(page.items);
      gridSource.replaceRows(page.items);
      hasLoadedQueue.value = true;
      nextCursor.value = page.nextCursor;
      previousCursor.value = page.previousCursor;
      _currentCursor = cursor;
    } catch (error) {
      if (isClosed || generation != _queueGeneration) return;
      errorMessage.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل قائمة طلبات الشبكات.',
      );
    } finally {
      if (!isClosed && generation == _queueGeneration) {
        isQueueLoading.value = false;
        isNavigatingCursor.value = false;
      }
    }
  }

  Future<void> selectNetwork(int networkId) async {
    if (!canView) return;

    final generation = ++_detailGeneration;
    isDetailLoading.value = true;
    selectedNetwork.value = null;
    commercialController.clear();
    rejectionReasonController.clear();
    rejectionReason.value = '';
    operationError.value = null;
    operationMessage.value = null;

    try {
      final network = await _getNetwork.execute(networkId);
      if (isClosed || generation != _detailGeneration) return;
      selectedNetwork.value = network;
      if (network.status == NetworkStatus.active && canViewBilling) {
        unawaited(commercialController.load(network.id));
      }
    } catch (error) {
      if (isClosed || generation != _detailGeneration) return;
      operationError.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر تحميل ملف الشبكة.',
      );
    } finally {
      if (!isClosed && generation == _detailGeneration) {
        isDetailLoading.value = false;
      }
    }
  }

  Future<void> goToNextPage() async {
    final cursor = nextCursor.value;
    if (cursor == null || isNavigatingCursor.value) return;
    isNavigatingCursor.value = true;
    await loadPendingNetworks(cursor: cursor);
  }

  Future<void> goToPreviousPage() async {
    final cursor = previousCursor.value;
    if (cursor == null || isNavigatingCursor.value) return;
    isNavigatingCursor.value = true;
    await loadPendingNetworks(cursor: cursor);
  }

  Future<void> refreshQueue() => loadPendingNetworks(cursor: _currentCursor);

  Future<void> approveSelectedNetwork() async {
    final selected = selectedNetwork.value;
    if (selected == null ||
        selected.status != NetworkStatus.pending ||
        !canApprove ||
        isProcessing.value) {
      return;
    }

    try {
      isProcessing.value = true;
      operationError.value = null;
      operationMessage.value = null;

      final result = await _approveNetwork.execute(selected.id);
      if (isClosed) return;

      final approved = result.data!;
      selectedNetwork.value = approved;
      if (canViewBilling) {
        unawaited(commercialController.load(approved.id, force: true));
      }
      operationMessage.value = result.message;
      _currentCursor = null;
      await loadPendingNetworks();
    } catch (error) {
      if (isClosed) return;
      operationError.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر اعتماد طلب الشبكة.',
      );
    } finally {
      if (!isClosed) isProcessing.value = false;
    }
  }

  Future<void> rejectSelectedNetwork() async {
    final selected = selectedNetwork.value;
    final reason = rejectionReasonController.text.trim();
    if (selected == null ||
        selected.status != NetworkStatus.pending ||
        !canReject ||
        isProcessing.value ||
        reason.length < 3 ||
        reason.length > 255) {
      return;
    }

    try {
      isProcessing.value = true;
      operationError.value = null;
      operationMessage.value = null;

      final result = await _rejectNetwork.execute(
        networkId: selected.id,
        reason: reason,
      );
      if (isClosed) return;

      selectedNetwork.value = result.data!;
      operationMessage.value = result.message;
      rejectionReasonController.clear();
      rejectionReason.value = '';
      _currentCursor = null;
      await loadPendingNetworks();
    } catch (error) {
      if (isClosed) return;
      operationError.value = AppException.sanitizeMessage(
        error,
        fallback: 'تعذر رفض طلب الشبكة.',
      );
    } finally {
      if (!isClosed) isProcessing.value = false;
    }
  }

  @override
  void onClose() {
    _queueGeneration++;
    _detailGeneration++;
    _searchWorker.dispose();
    rejectionReasonController.dispose();
    searchController.dispose();
    gridSource.disposeColumnLayoutNotifier();
    super.onClose();
  }
}
