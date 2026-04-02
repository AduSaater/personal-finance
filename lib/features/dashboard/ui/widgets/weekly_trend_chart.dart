import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:personal_finance/core/theme/app_theme.dart';
import 'package:personal_finance/models/transaction_model.dart';
import 'package:personal_finance/models/transaction_enums.dart';

class WeeklyTrendChart extends StatelessWidget {
  final List<Transaction> transactions;

  const WeeklyTrendChart({
    super.key,
    required this.transactions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      padding: const EdgeInsets.fromLTRB(10, 20, 20, 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: transactions.isEmpty 
                  ? [const FlSpot(0, 0), const FlSpot(6, 0)]
                  : _generateChartSpots(transactions),
              isCurved: true,
              color: AppTheme.primaryColor,
              barWidth: 4,
              isStrokeCapRound: true,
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
    ).animate().fadeIn(delay: 100.ms).scale();
  }

  List<FlSpot> _generateChartSpots(List<Transaction> transactions) {
    final now = DateTime.now();
    final Map<int, double> dailyTotals = {};

    for (int i = 0; i < 7; i++) {
      dailyTotals[i] = 0;
    }

    for (var tx in transactions) {
      if (tx.type == TransactionType.expense) {
        final dayIndex = now.difference(tx.date).inDays;
        if (dayIndex >= 0 && dayIndex < 7) {
          dailyTotals[dayIndex] = (dailyTotals[dayIndex] ?? 0) + tx.amount;
        }
      }
    }

    return List.generate(7, (index) {
      final x = index.toDouble();
      final y = dailyTotals[6 - index]! / 1000;
      return FlSpot(x, y);
    });
  }
}
