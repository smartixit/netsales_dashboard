import 'package:flutter/widgets.dart';
import 'package:netsales_dashboard/widgets/forui/forui.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_directory_entity.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_callbacks.dart';
import 'package:netsales_dashboard/features/platform_networks/presentation/models/platform_network_directory_view_data.dart';
import 'package:netsales_dashboard/widgets/data_grid/app_data_grid.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_features.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_pagination.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_state.dart';

class PlatformNetworkDirectoryTable extends StatelessWidget {
  const PlatformNetworkDirectoryTable({
    required this.data,
    required this.callbacks,
    super.key,
  });

  final PlatformNetworkDirectoryViewData data;
  final PlatformNetworkDirectoryCallbacks callbacks;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'الشبكات المسجلة في المنصة',
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 6),
      const Text(
        'استعراض الكيانات المستقلة وعلاقاتها التشغيلية دون الخلط بينها وبين العضويات أو الالتزامات التجارية.',
      ),
      const SizedBox(height: 18),
      ForuiCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ForuiTextFormField(
                control: ForuiTextFieldControl.lifted(
                  value: data.searchInput,
                  onChange: callbacks.onSearchChanged,
                ),
                label: const Text('البحث عن شبكة'),
                hint: 'اسم الشبكة أو المالك أو بيانات الاتصال',
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 570,
                child: AppDataGrid<PlatformNetworkDirectoryEntity>(
                  source: data.gridSource,
                  title: 'دليل الشبكات',
                  subtitle: 'البيانات من سجل الشبكات المركزي',
                  viewState: data.isLoading && data.isEmpty
                      ? AppDataGridViewState.loading
                      : data.errorMessage != null && data.isEmpty
                          ? AppDataGridViewState.error
                          : data.isEmpty
                              ? AppDataGridViewState.empty
                              : AppDataGridViewState.success,
                  errorMessage:
                      data.errorMessage ?? 'تعذر تحميل دليل الشبكات.',
                  onRetry: callbacks.onRetry,
                  emptyTitle: 'لا توجد شبكات',
                  emptyMessage: 'لا توجد سجلات مطابقة لمعايير البحث الحالية.',
                  features: const AppDataGridFeatures(
                    dataMode: AppDataGridDataMode.remote,
                    allowSorting: false,
                    allowFiltering: false,
                    allowSelection: false,
                    allowColumnResizing: true,
                    allowColumnDragging: true,
                    rowHeight: 64,
                  ),
                  pagination: AppDataGridPagination.cursorBased(
                    hasPrevious: data.previousCursor != null,
                    hasNext: data.nextCursor != null,
                    isLoading: data.isLoading,
                    onPrevious: callbacks.onPreviousPage,
                    onNext: callbacks.onNextPage,
                    pageLabel: 'تصفح الشبكات',
                  ),
                  onCellTap: callbacks.onNetworkCellTap,
                ),
              ),
              if (data.errorMessage != null)
                ForuiAlert(
                  variant: ForuiAlertVariant.destructive,
                  title: const Text('تعذر تحميل الشبكات'),
                  subtitle: Text(data.errorMessage!),
                ),
            ],
          ),
        ),
      ),
    ],
  );
}
