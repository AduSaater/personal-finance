import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:personal_finance/core/theme/app_theme.dart';
import 'package:personal_finance/models/transaction_model.dart';
import 'package:personal_finance/models/transaction_enums.dart';
import 'package:personal_finance/models/user_model.dart';

class RecentActivityList extends StatelessWidget {
  final List<Transaction> transactions;
  final UserProfile? user;

  const RecentActivityList({
    super.key,
    required this.transactions,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Icon(Icons.receipt_long_outlined, size: 48, color: AppTheme.getMutedColor(context).withOpacity(0.5)),
              const SizedBox(height: 16),
              Text('No transactions yet', style: TextStyle(color: AppTheme.getMutedColor(context))),
            ],
          ),
        ),
      );
    }

    final recentItems = transactions.take(5).toList();

    return Column(
      children: recentItems.map((tx) => _buildActivityItem(tx, user, context)).toList(),
    );
  }

  Widget _buildActivityItem(Transaction tx, UserProfile? user, BuildContext context) {
    final bool isExpense = tx.type == TransactionType.expense;
    final currencySymbol = user?.currencySymbol ?? '₹';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.black.withOpacity(0.03)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (isExpense ? AppTheme.accentColor : AppTheme.secondaryColor).withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              _getCategoryIcon(tx.category),
              color: isExpense ? AppTheme.accentColor : AppTheme.secondaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.category.label,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.getBodyColor(context)),
                ),
                Text(
                  tx.note ?? (isExpense ? 'Spent on ${tx.category.label}' : 'Received as ${tx.category.label}'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppTheme.getMutedColor(context), fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isExpense ? '-' : '+'}$currencySymbol${tx.amount.toStringAsFixed(0)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isExpense ? AppTheme.accentColor : AppTheme.secondaryColor,
                ),
              ),
              Text(
                DateFormat('MMM d').format(tx.date),
                style: TextStyle(color: AppTheme.getMutedColor(context), fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().slideX(begin: 0.1);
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
