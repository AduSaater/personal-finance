import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finance/core/theme/app_theme.dart';
import 'package:personal_finance/models/transaction_enums.dart';
import 'package:personal_finance/models/transaction_model.dart';
import 'package:personal_finance/features/transactions/transaction_repository.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:personal_finance/features/auth/auth_provider.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsStreamProvider);
    final user = ref.watch(authProvider);
    final currencySymbol = user?.currencySymbol ?? '₹';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
        centerTitle: true,
      ),
      body: transactionsAsync.when(
        data: (transactions) => _buildInsights(context, transactions, currencySymbol),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildInsights(BuildContext context, List<Transaction> transactions, String currencySymbol) {
    if (transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart_rounded, size: 64, color: AppTheme.getMutedColor(context).withOpacity(0.3)),
            const SizedBox(height: 16),
            Text('Add transactions to see insights', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.getBodyColor(context))),
          ],
        ),
      );
    }

    final categoryMap = <TransactionCategory, double>{};
    double totalExpense = 0;

    for (var tx in transactions) {
      if (tx.type == TransactionType.expense) {
        categoryMap[tx.category] = (categoryMap[tx.category] ?? 0) + tx.amount;
        totalExpense += tx.amount;
      }
    }

    if (totalExpense == 0) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.money_off_rounded, size: 64, color: AppTheme.getMutedColor(context).withOpacity(0.3)),
            const SizedBox(height: 16),
            Text('No expenses recorded yet', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.getBodyColor(context))),
          ],
        ),
      );
    }

    final sortedCategories = categoryMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final colors = [
      AppTheme.primaryColor,
      AppTheme.secondaryColor,
      AppTheme.accentColor,
      const Color(0xFFF59E0B), // Amber
      const Color(0xFF8B5CF6), // Violet
      const Color(0xFFEC4899), // Pink
      const Color(0xFF06B6D4), // Cyan
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Spending Analysis',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.getBodyColor(context)),
          ),
          const SizedBox(height: 4),
          Text(
            'Detailed breakdown of your expenses',
            style: TextStyle(color: AppTheme.getMutedColor(context), fontSize: 14),
          ),
          const SizedBox(height: 40),
          _buildPieChart(context, categoryMap, totalExpense, colors),
          const SizedBox(height: 32),
          _buildLegend(context, categoryMap, colors),
          const SizedBox(height: 48),
          const SizedBox(height: 48),
          _buildSummaryHighlights(context, transactions, currencySymbol),
          const SizedBox(height: 48),
          Text(
            'Spending Trend',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.getBodyColor(context)),
          ),
          const SizedBox(height: 16),
          _buildMonthlyTrend(context, transactions, currencySymbol),
          const SizedBox(height: 48),
          Text(
            'Category Breakdown',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.getBodyColor(context)),
          ),
          const SizedBox(height: 16),
          ...sortedCategories.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return _buildCategoryCard(context, item.key, item.value, totalExpense, currencySymbol, colors[index % colors.length]);
          }),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSummaryHighlights(BuildContext context, List<Transaction> transactions, String symbol) {
    // Week vs Last Week
    final now = DateTime.now();
    final thisWeekStart = now.subtract(Duration(days: now.weekday - 1));
    final lastWeekStart = thisWeekStart.subtract(const Duration(days: 7));

    double thisWeekExp = 0;
    double lastWeekExp = 0;
    final categoryCounts = <TransactionCategory, int>{};

    for (var tx in transactions) {
      if (tx.type == TransactionType.expense) {
        if (tx.date.isAfter(thisWeekStart)) thisWeekExp += tx.amount;
        else if (tx.date.isAfter(lastWeekStart) && tx.date.isBefore(thisWeekStart)) lastWeekExp += tx.amount;
        
        categoryCounts[tx.category] = (categoryCounts[tx.category] ?? 0) + 1;
      }
    }

    final diff = thisWeekExp - lastWeekExp;
    final percentChange = lastWeekExp > 0 ? (diff / lastWeekExp * 100) : 0.0;
    final isIncrease = diff > 0;

    final mostFrequent = categoryCounts.entries.isEmpty 
        ? null 
        : (categoryCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Stats',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.getBodyColor(context)),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildHighlightCard(
              context,
              'Weekly Change',
              '${isIncrease ? '+' : ''}${percentChange.toStringAsFixed(1)}%',
              isIncrease ? Icons.trending_up : Icons.trending_down,
              isIncrease ? AppTheme.accentColor : AppTheme.secondaryColor,
              subtitle: 'vs last week',
            ),
            const SizedBox(width: 16),
            _buildHighlightCard(
              context,
              'Frequent',
              mostFrequent?.label ?? 'N/A',
              Icons.repeat_rounded,
              AppTheme.primaryColor,
              subtitle: 'Most used category',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHighlightCard(BuildContext context, String title, String value, IconData icon, Color color, {required String subtitle}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 12),
            Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppTheme.getBodyColor(context))),
            const SizedBox(height: 4),
            Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.getBodyColor(context))),
            Text(subtitle, style: TextStyle(fontSize: 10, color: AppTheme.getMutedColor(context))),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyTrend(BuildContext context, List<Transaction> transactions, String symbol) {
    final now = DateTime.now();
    final Map<int, double> dailyExp = {};
    for (int i = 0; i < 30; i++) dailyExp[i] = 0;

    for (var tx in transactions) {
      if (tx.type == TransactionType.expense) {
        final dayIndex = now.difference(tx.date).inDays;
        if (dayIndex >= 0 && dayIndex < 30) {
          dailyExp[29 - dayIndex] = (dailyExp[29 - dayIndex] ?? 0) + tx.amount;
        }
      }
    }

    return Container(
      height: 200,
      padding: const EdgeInsets.only(top: 24, right: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.02)),
      ),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: dailyExp.entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
              isCurved: true,
              color: AppTheme.primaryColor,
              barWidth: 3,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [AppTheme.primaryColor.withOpacity(0.2), AppTheme.primaryColor.withOpacity(0)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildPieChart(BuildContext context, Map<TransactionCategory, double> data, double total, List<Color> colors) {
    int index = 0;
    final List<PieChartSectionData> sections = data.entries.map((entry) {
      final percentage = (entry.value / total * 100);
      final color = colors[index % colors.length];
      index++;
      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: '${percentage.toStringAsFixed(0)}%',
        radius: 70,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
        badgeWidget: _getIconCircle(_getCategoryIcon(entry.key), color, context),
        badgePositionPercentageOffset: 1.1,
      );
    }).toList();

    return SizedBox(
      height: 240,
      child: PieChart(
        PieChartData(
          sections: sections,
          centerSpaceRadius: 50,
          sectionsSpace: 4,
          startDegreeOffset: 270,
        ),
      ),
    ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack);
  }

  Widget _getIconCircle(IconData icon, Color color, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Icon(icon, size: 14, color: color),
    );
  }

  Widget _buildLegend(BuildContext context, Map<TransactionCategory, double> data, List<Color> colors) {
    int index = 0;
    return Wrap(
      spacing: 16,
      runSpacing: 12,
      children: data.entries.map((entry) {
        final color = colors[index % colors.length];
        index++;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 6),
            Text(entry.key.label, style: TextStyle(fontSize: 12, color: AppTheme.getMutedColor(context), fontWeight: FontWeight.w500)),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildCategoryCard(BuildContext context, TransactionCategory category, double amount, double total, String currencySymbol, Color color) {
    final percentage = amount / total;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withOpacity(0.03)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
            child: Icon(_getCategoryIcon(category), color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(category.label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text('$currencySymbol${amount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percentage,
                    backgroundColor: color.withOpacity(0.05),
                    valueColor: AlwaysStoppedAnimation(color),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms).slideX(begin: 0.1);
  }

  IconData _getCategoryIcon(TransactionCategory category) {
    switch (category) {
      case TransactionCategory.food: return Icons.restaurant_rounded;
      case TransactionCategory.transport: return Icons.directions_bus_rounded;
      case TransactionCategory.shopping: return Icons.shopping_bag_rounded;
      case TransactionCategory.salary: return Icons.payments_rounded;
      case TransactionCategory.freelance: return Icons.work_outline_rounded;
      case TransactionCategory.entertainment: return Icons.movie_creation_outlined;
      case TransactionCategory.bills: return Icons.receipt_long_rounded;
      case TransactionCategory.rent: return Icons.home_rounded;
      case TransactionCategory.health: return Icons.medical_services_outlined;
      case TransactionCategory.education: return Icons.school_outlined;
      case TransactionCategory.investment: return Icons.trending_up_rounded;
      default: return Icons.category_outlined;
    }
  }
}
