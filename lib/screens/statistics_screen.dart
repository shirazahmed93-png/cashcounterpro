import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../models/cash_entry.dart';
import '../services/hive_service.dart';
import '../utils/constants.dart';
import '../utils/currency_formatter.dart';
import '../widgets/custom_banner_ad.dart';
import '../main.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  List<CashEntry> _entries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadStatistics();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadStatistics() async {
    setState(() => _isLoading = true);

    try {
      _entries = HiveService().getAllCashEntries();
    } catch (e) {
      print('Error loading statistics: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = ref.watch(premiumProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.pie_chart), text: 'Overview'),
            Tab(icon: Icon(Icons.bar_chart), text: 'Denominations'),
            Tab(icon: Icon(Icons.show_chart), text: 'Trends'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Banner Ad (only for non-premium users)
          if (!isPremium) const CustomBannerAd(),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _entries.isEmpty
                    ? _buildEmptyState()
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _buildOverviewTab(),
                          _buildDenominationsTab(),
                          _buildTrendsTab(),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.bar_chart_outlined,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No Data Available',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start counting cash to see statistics',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ).animate().fadeIn().scale(),
    );
  }

  Widget _buildOverviewTab() {
    final totalAmount =
        _entries.fold<double>(0, (sum, entry) => sum + entry.totalAmount);
    final totalEntries = _entries.length;
    final averageAmount = totalEntries > 0 ? totalAmount / totalEntries : 0.0;

    final totalNotes =
        _entries.fold<int>(0, (sum, entry) => sum + entry.totalNotes);
    final totalCoins =
        _entries.fold<int>(0, (sum, entry) => sum + entry.totalCoins);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary Cards
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Total Amount',
                  CurrencyFormatter.formatCompactCurrency(totalAmount),
                  Icons.account_balance_wallet,
                  AppConstants.primaryGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Total Entries',
                  totalEntries.toString(),
                  Icons.receipt_long,
                  AppConstants.accentGold,
                ),
              ),
            ],
          ).animate().fadeIn(delay: 100.ms).slide(begin: const Offset(0, 0.2)),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Average Amount',
                  CurrencyFormatter.formatCompactCurrency(averageAmount),
                  Icons.trending_up,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Total Items',
                  '${totalNotes + totalCoins}',
                  Icons.calculate,
                  Colors.purple,
                ),
              ),
            ],
          ).animate().fadeIn(delay: 200.ms).slide(begin: const Offset(0, 0.2)),

          const SizedBox(height: 32),

          // Notes vs Coins Chart
          Text(
            'Notes vs Coins Distribution',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ).animate().fadeIn(delay: 300.ms),

          const SizedBox(height: 16),

          SizedBox(
            height: 200,
            child: _buildNotesCoinsChart(totalNotes, totalCoins),
          )
              .animate()
              .fadeIn(delay: 400.ms)
              .scale(begin: const Offset(0.8, 0.8)),

          const SizedBox(height: 32),

          // Recent Activity
          Text(
            'Recent Activity',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ).animate().fadeIn(delay: 500.ms),

          const SizedBox(height: 16),

          ..._entries.take(5).toList().asMap().entries.map((entry) {
            final index = entry.key;
            final cashEntry = entry.value;
            return _buildRecentActivityItem(cashEntry)
                .animate()
                .fadeIn(delay: Duration(milliseconds: 600 + (index * 100)))
                .slide(begin: const Offset(1, 0));
          }),
        ],
      ),
    );
  }

  Widget _buildDenominationsTab() {
    final denominationTotals = HiveService().getTotalDenominationCounts();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Denomination Breakdown',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ).animate().fadeIn(),
          const SizedBox(height: 24),
          SizedBox(
            height: 300,
            child: _buildDenominationChart(denominationTotals),
          )
              .animate()
              .fadeIn(delay: 200.ms)
              .scale(begin: const Offset(0.9, 0.9)),
          const SizedBox(height: 32),
          Text(
            'Detailed Breakdown',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ).animate().fadeIn(delay: 400.ms),
          const SizedBox(height: 16),
          ...AppConstants.allDenominations.asMap().entries.map((entry) {
            final index = entry.key;
            final denom = entry.value;
            final count = denominationTotals[denom] ?? 0;
            final totalValue = denom * count;

            return _buildDenominationDetailItem(denom, count, totalValue)
                .animate()
                .fadeIn(delay: Duration(milliseconds: 500 + (index * 50)))
                .slide(begin: const Offset(-1, 0));
          }),
        ],
      ),
    );
  }

  Widget _buildTrendsTab() {
    if (_entries.length < 2) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.show_chart,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Not Enough Data',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add more entries to see trends',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ).animate().fadeIn().scale(),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Amount Trends',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ).animate().fadeIn(),
          const SizedBox(height: 24),
          SizedBox(
            height: 250,
            child: _buildTrendChart(),
          ).animate().fadeIn(delay: 200.ms).slide(begin: const Offset(0, 0.2)),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesCoinsChart(int totalNotes, int totalCoins) {
    return PieChart(
      PieChartData(
        sections: [
          PieChartSectionData(
            value: totalNotes.toDouble(),
            title: 'Notes\n$totalNotes',
            color: AppConstants.primaryGreen,
            radius: 80,
            titleStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          PieChartSectionData(
            value: totalCoins.toDouble(),
            title: 'Coins\n$totalCoins',
            color: AppConstants.accentGold,
            radius: 80,
            titleStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
        sectionsSpace: 4,
        centerSpaceRadius: 60,
      ),
    );
  }

  Widget _buildDenominationChart(Map<int, int> denominationTotals) {
    final sortedEntries = denominationTotals.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));

    return BarChart(
      BarChartData(
        barGroups: sortedEntries.asMap().entries.map((entry) {
          final index = entry.key;
          final mapEntry = entry.value;
          final denom = mapEntry.key;
          final count = mapEntry.value;

          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: count.toDouble(),
                color: AppConstants.denominationColors[denom] ??
                    AppConstants.primaryGreen,
                width: 20,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ],
          );
        }).toList(),
        titlesData: FlTitlesData(
          leftTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: true)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() < sortedEntries.length) {
                  final denom = sortedEntries[value.toInt()].key;
                  return Text('₹$denom', style: const TextStyle(fontSize: 10));
                }
                return const Text('');
              },
            ),
          ),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: true),
      ),
    );
  }

  Widget _buildTrendChart() {
    final spots = _entries.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.totalAmount);
    }).toList();

    return LineChart(
      LineChartData(
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppConstants.primaryGreen,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppConstants.primaryGreen.withOpacity(0.2),
            ),
          ),
        ],
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                return Text(
                  CurrencyFormatter.formatCompactCurrency(value),
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                return Text('${value.toInt() + 1}',
                    style: const TextStyle(fontSize: 10));
              },
            ),
          ),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: true),
      ),
    );
  }

  Widget _buildRecentActivityItem(CashEntry entry) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppConstants.primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.account_balance_wallet,
              color: AppConstants.primaryGreen,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.formattedAmount,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  entry.formattedDate,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                ),
              ],
            ),
          ),
          Text(
            entry.summary,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppConstants.primaryGreen,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildDenominationDetailItem(
      int denomination, int count, int totalValue) {
    final color = AppConstants.denominationColors[denomination] ??
        AppConstants.primaryGreen;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 30,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                '₹$denomination',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Count: $count',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  'Total: ${CurrencyFormatter.formatCurrency(totalValue.toDouble())}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
