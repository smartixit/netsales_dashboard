class PlatformDashboardMetricViewData {
  const PlatformDashboardMetricViewData({
    required this.title,
    required this.value,
    required this.description,
    this.unit,
  });

  final String title;
  final String value;
  final String description;
  final String? unit;
}
