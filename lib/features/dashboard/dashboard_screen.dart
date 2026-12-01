import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/dashboard_model.dart';
import '../../data/repositories/dashboard_repository.dart';
import '../../providers/auth_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedPeriod = 'today';
  DashboardSummaryModel? _summary;
  String? _aiInsight;
  bool _isLoading = true;
  bool _isAiLoading = false;
  String? _error;

  static const _periods = [
    ('today', 'Hari Ini'),
    ('week', '7 Hari'),
    ('month', 'Bulan Ini'),
    ('year', 'Tahun Ini'),
  ];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard({bool loadAi = true}) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final repo = context.read<DashboardRepository>();
    final user = context.read<AuthProvider>().user;

    try {
      final summary = await repo.fetchSummary(period: _selectedPeriod);
      if (mounted) {
        setState(() {
          _summary = summary;
          _isLoading = false;
        });
      }

      if (loadAi && (user?.canAccessFinance ?? false) && _aiInsight == null) {
        _loadAiInsight();
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadAiInsight({bool refresh = false}) async {
    setState(() => _isAiLoading = true);
    try {
      final insight = await context
          .read<DashboardRepository>()
          .fetchBusinessInsight(refresh: refresh);
      if (mounted) {
        setState(() => _aiInsight = insight);
      }
    } on ApiException {
      // Abaikan diam-diam agar tidak mengganggu dashboard utama
    } finally {
      if (mounted) setState(() => _isAiLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final theme = Theme.of(context);
    final canFinance = user?.canAccessFinance ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, ${user?.name ?? 'User'}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(
              AppFormatters.roleLabel(user?.primaryRole),
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            onPressed: () => _loadDashboard(loadAi: false),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _loadDashboard(loadAi: false),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      const SizedBox(height: 60),
                      Icon(
                        Icons.cloud_off_rounded,
                        size: 56,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => _loadDashboard(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (canFinance) ...[
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _periods.map((entry) {
                              final isSelected = _selectedPeriod == entry.$1;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(entry.$2),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    if (selected && _selectedPeriod != entry.$1) {
                                      setState(() => _selectedPeriod = entry.$1);
                                      _loadDashboard(loadAi: false);
                                    }
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_summary != null)
                          Text(
                            _summary!.periodLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        const SizedBox(height: 12),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.55,
                          children: [
                            _KpiCard(
                              title: 'Pemasukan',
                              value: AppFormatters.rupiah(_summary?.income),
                              icon: Icons.arrow_downward_rounded,
                              color: const Color(0xFF059669),
                            ),
                            _KpiCard(
                              title: 'Pengeluaran',
                              value: AppFormatters.rupiah(_summary?.expense),
                              icon: Icons.arrow_upward_rounded,
                              color: const Color(0xFFE11D48),
                            ),
                            _KpiCard(
                              title: 'Arus Kas Bersih',
                              value: AppFormatters.rupiah(_summary?.profit),
                              icon: Icons.account_balance_wallet_outlined,
                              color: const Color(0xFF0F766E),
                            ),
                            _KpiCard(
                              title: 'Servis Aktif',
                              value: '${_summary?.activeServices ?? 0} Unit',
                              icon: Icons.build_circle_outlined,
                              color: const Color(0xFF2563EB),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (_summary != null && _summary!.financeChart.isNotEmpty)
                          _FinanceChartCard(points: _summary!.financeChart),
                        const SizedBox(height: 16),
                        _AiInsightCard(
                          insight: _aiInsight,
                          isLoading: _isAiLoading,
                          onRefresh: () => _loadAiInsight(refresh: true),
                        ),
                      ] else ...[
                        _KpiCard(
                          title: 'Total Antrean Servis Aktif',
                          value: '${_summary?.activeServices ?? 0} Unit',
                          icon: Icons.build_circle_outlined,
                          color: const Color(0xFF2563EB),
                        ),
                      ],
                      const SizedBox(height: 16),
                      if (_summary != null)
                        _ServiceStatusBreakdownCard(
                          counts: _summary!.serviceCounts,
                        ),
                    ],
                  ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FinanceChartCard extends StatelessWidget {
  final List<DashboardFinancePoint> points;

  const _FinanceChartCard({required this.points});

  @override
  Widget build(BuildContext context) {
    final maxY = points.fold<double>(0, (prev, p) {
      final m = p.income > p.expense ? p.income : p.expense;
      return m > prev ? m : prev;
    });

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tren Arus Kas',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    _LegendDot(color: Color(0xFF059669), label: 'Masuk'),
                    SizedBox(width: 12),
                    _LegendDot(color: Color(0xFFE11D48), label: 'Keluar'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 190,
              child: BarChart(
                BarChartData(
                  maxY: maxY > 0 ? maxY * 1.2 : 100000,
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        getTitlesWidget: (val, _) {
                          final idx = val.toInt();
                          if (idx < 0 || idx >= points.length) return const SizedBox.shrink();
                          if (points.length > 12 && idx % 3 != 0) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              points[idx].label,
                              style: const TextStyle(fontSize: 10),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: List.generate(points.length, (i) {
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: points[i].income,
                          color: const Color(0xFF059669),
                          width: points.length > 15 ? 4 : 7,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        BarChartRodData(
                          toY: points[i].expense,
                          color: const Color(0xFFE11D48),
                          width: points.length > 15 ? 4 : 7,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}

class _AiInsightCard extends StatelessWidget {
  final String? insight;
  final bool isLoading;
  final VoidCallback onRefresh;

  const _AiInsightCard({
    required this.insight,
    required this.isLoading,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'AI Copilot Insight Harian',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: isLoading ? null : onRefresh,
                  icon: isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              insight ?? 'Memuat analisis bisnis hari ini...',
              style: const TextStyle(fontSize: 13, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceStatusBreakdownCard extends StatelessWidget {
  final List<DashboardServiceStatusCount> counts;

  const _ServiceStatusBreakdownCard({required this.counts});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Distribusi Status Servis',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (counts.isEmpty)
              const Text(
                'Belum ada data servis.',
                style: TextStyle(color: Colors.grey),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: counts.map((item) {
                  final color = AppFormatters.serviceStatusColor(item.status);
                  return Chip(
                    avatar: CircleAvatar(
                      backgroundColor: color,
                      child: Text(
                        '${item.count}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    label: Text(
                      AppFormatters.serviceStatusLabel(item.status),
                      style: const TextStyle(fontSize: 12),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

