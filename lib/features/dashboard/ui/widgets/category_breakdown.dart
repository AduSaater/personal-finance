import 'package:flutter/material.dart';
import 'package:personal_finance/core/theme/app_theme.dart';
import 'package:personal_finance/models/transaction_enums.dart';

class CategoryBreakdown extends StatelessWidget {
  final Map<TransactionCategory, double> totals;
  final double totalAll;
  final String symbol;

  const CategoryBreakdown({
    super.key,
    required this.totals,
    required this.totalAll,
    required this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    if (totals.isEmpty) {
      return Container(
        height: 100,
        alignment: Alignment.center,
        child: Text('No spending data yet', style: TextStyle(color: AppTheme.getMutedColor(context))),
      );
    }

    final sorted = totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top3 = sorted.take(3).toList();

    return Column(
      children: top3.map((entry) {
        final percentage = totalAll == 0 ? 0.0 : entry.value / totalAll;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(_getCategoryIcon(entry.key), size: 16, color: AppTheme.primaryColor),
                      const SizedBox(width: 8),
                      Text(entry.key.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  Text('$symbol${entry.value.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percentage,
                  minHeight: 6,
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.05),
                  valueColor: const AlwaysStoppedAnimation(AppTheme.primaryColor),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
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
