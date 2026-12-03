import 'package:flutter/material.dart';
import 'package:netsales_dashboard/core/enums/network_status.dart';
import 'package:netsales_dashboard/core/presentation/enums/enum_presentation_registry.dart';
import 'package:netsales_dashboard/core/themes/app_typography.dart';
import 'package:netsales_dashboard/features/platform_networks/domain/entities/platform_network_review_entity.dart';
import 'package:netsales_dashboard/widgets/badges/custom_status_badge.dart';
import 'package:netsales_dashboard/widgets/data_grid/adapters/net_sales_data_grid_source.dart';
import 'package:netsales_dashboard/widgets/data_grid/models/app_data_grid_column.dart';
import 'package:netsales_dashboard/widgets/images/custom_cached_image.dart';

class PlatformNetworkReviewGridSource
    extends NetSalesDataGridSource<PlatformNetworkReviewEntity> {
  PlatformNetworkReviewGridSource()
    : super(
        items: const <PlatformNetworkReviewEntity>[],
        columns: _columns,
      );

  static final List<AppDataGridColumn<PlatformNetworkReviewEntity>> _columns = [
    AppDataGridColumn<PlatformNetworkReviewEntity>(
      name: 'network',
      label: 'الشبكة',
      valueGetter: (item) => item.name,
      cellBuilder: (context, item, value) => Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: CustomCachedImage.logo(
              url: item.logoUrl,
              size: 40,
              fallbackText: item.name.isEmpty ? 'N' : item.name.substring(0, 1),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleSmall.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.networkUuid.isEmpty
                      ? 'معرف الشبكة غير متاح'
                      : item.networkUuid,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      width: 250,
      allowSorting: false,
      allowFiltering: false,
    ),
    AppDataGridColumn<PlatformNetworkReviewEntity>(
      name: 'owner',
      label: 'مالك الشبكة',
      valueGetter: (item) => item.holderName ?? '—',
      width: 160,
      allowSorting: false,
      allowFiltering: false,
    ),
    AppDataGridColumn<PlatformNetworkReviewEntity>(
      name: 'phone',
      label: 'رقم التواصل',
      valueGetter: (item) => item.phoneNumber ?? '—',
      width: 145,
      allowSorting: false,
      allowFiltering: false,
    ),
    AppDataGridColumn<PlatformNetworkReviewEntity>(
      name: 'location',
      label: 'النطاق الجغرافي',
      valueGetter: (item) =>
          item.locationLabel.isEmpty ? '—' : item.locationLabel,
      width: 210,
      allowSorting: false,
      allowFiltering: false,
    ),
    AppDataGridColumn<PlatformNetworkReviewEntity>(
      name: 'created',
      label: 'تاريخ الطلب',
      valueGetter: (item) => item.createdAt ?? '—',
      width: 150,
      allowSorting: false,
      allowFiltering: false,
    ),
    AppDataGridColumn<PlatformNetworkReviewEntity>(
      name: 'status',
      label: 'الحالة',
      valueGetter: (item) => item.statusLabel,
      cellBuilder: (context, item, value) => CustomStatusBadge.fromPresentation(
        EnumPresentationRegistry.resolveNetworkStatus(
          item.status,
          serverLabel: item.statusLabel,
        ),
        isCompact: true,
        showDot: true,
      ),
      width: 130,
      allowSorting: false,
      allowFiltering: false,
    ),
  ];
}
