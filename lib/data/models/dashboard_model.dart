double? _parseNullableDouble(dynamic value) {
  if (value == null) return null;
  double? parsed;
  if (value is num) {
    parsed = value.toDouble();
  } else if (value is String) {
    parsed = double.tryParse(value.trim());
  }
  if (parsed == null || !parsed.isFinite) return null;
  return parsed;
}

int _parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.isFinite ? value.toInt() : fallback;
  if (value is String) {
    return int.tryParse(value.trim()) ??
        double.tryParse(value.trim())?.toInt() ??
        fallback;
  }
  return fallback;
}

Map<String, dynamic> _asStringMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

class DashboardFinancePoint {
  final String label;
  final String date;
  final double income;
  final double expense;

  const DashboardFinancePoint({
    required this.label,
    required this.date,
    required this.income,
    required this.expense,
  });

  factory DashboardFinancePoint.fromJson(Map<String, dynamic> json) {
    return DashboardFinancePoint(
      label: json['label']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      income: _parseNullableDouble(json['income']) ?? 0,
      expense: _parseNullableDouble(json['expense']) ?? 0,
    );
  }
}

class DashboardServiceStatusCount {
  final String status;
  final int count;

  const DashboardServiceStatusCount({
    required this.status,
    required this.count,
  });

  factory DashboardServiceStatusCount.fromJson(Map<String, dynamic> json) {
    return DashboardServiceStatusCount(
      status: json['status']?.toString() ?? '',
      count: _parseInt(json['count']),
    );
  }
}

class DashboardSummaryModel {
  final String period;
  final String periodLabel;
  final double? income;
  final double? expense;
  final double? profit;
  final int activeServices;
  final List<DashboardFinancePoint> financeChart;
  final List<DashboardServiceStatusCount> serviceCounts;

  const DashboardSummaryModel({
    required this.period,
    required this.periodLabel,
    this.income,
    this.expense,
    this.profit,
    required this.activeServices,
    required this.financeChart,
    required this.serviceCounts,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    final stats = _asStringMap(json['stats']);
    final chartData = _asStringMap(json['chart_data']);

    final financeRaw = chartData['finance'] is List
        ? chartData['finance'] as List
        : const [];
    final servicesRaw = chartData['services'] is List
        ? chartData['services'] as List
        : const [];

    return DashboardSummaryModel(
      period: json['period']?.toString() ?? 'today',
      periodLabel: json['period_label']?.toString() ?? '',
      income: _parseNullableDouble(stats['income']),
      expense: _parseNullableDouble(stats['expense']),
      profit: _parseNullableDouble(stats['profit']),
      activeServices: _parseInt(stats['active_services']),
      financeChart: financeRaw
          .whereType<Map>()
          .map((e) => DashboardFinancePoint.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      serviceCounts: servicesRaw
          .whereType<Map>()
          .map((e) => DashboardServiceStatusCount.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}
