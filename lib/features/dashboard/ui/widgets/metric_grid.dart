import 'package:flutter/material.dart';
import 'package:personal_finance/core/theme/app_theme.dart';

class MetricGrid extends StatelessWidget {
  final double income;
  final double expense;
  final String symbol;

  const MetricGrid({
    super.key,
    required this.income,
    required this.expense,
    required this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildSmallMetricCard(context, 'Total Income', '$symbol${income.toStringAsFixed(0)}', AppTheme.secondaryColor, Icons.trending_up),
        const SizedBox(width: 16),
        _buildSmallMetricCard(context, 'Total Expenses', '$symbol${expense.toStringAsFixed(0)}', AppTheme.accentColor, Icons.trending_down),
      ],
    );
  }

  Widget _buildSmallMetricCard(BuildContext context, String title, String value, Color color, IconData icon) {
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
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(height: 12),
            Text(title, style: TextStyle(color: AppTheme.getMutedColor(context), fontSize: 12)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.getBodyColor(context))),
          ],
        ),
      ),
    );
  }
}
