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
      income: (json['income'] as num?)?.toDouble() ?? 0,
      expense: (json['expense'] as num?)?.toDouble() ?? 0,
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
      count: (json['count'] as num?)?.toInt() ?? 0,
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
    final stats = (json['stats'] as Map<String, dynamic>?) ?? {};
    final chartData = (json['chart_data'] as Map<String, dynamic>?) ?? {};

    final financeRaw = (chartData['finance'] as List?) ?? const [];
    final servicesRaw = (chartData['services'] as List?) ?? const [];

    return DashboardSummaryModel(
      period: json['period']?.toString() ?? 'today',
      periodLabel: json['period_label']?.toString() ?? '',
      income: (stats['income'] as num?)?.toDouble(),
      expense: (stats['expense'] as num?)?.toDouble(),
      profit: (stats['profit'] as num?)?.toDouble(),
      activeServices: (stats['active_services'] as num?)?.toInt() ?? 0,
      financeChart: financeRaw
          .whereType<Map<String, dynamic>>()
          .map(DashboardFinancePoint.fromJson)
          .toList(),
      serviceCounts: servicesRaw
          .whereType<Map<String, dynamic>>()
          .map(DashboardServiceStatusCount.fromJson)
          .toList(),
    );
  }
}

