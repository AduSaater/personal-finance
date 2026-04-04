import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finance/features/transactions/transaction_repository.dart';
import 'package:personal_finance/models/transaction_enums.dart';
import 'package:personal_finance/models/transaction_model.dart';
import 'package:personal_finance/features/auth/auth_provider.dart';

class DashboardData {
  final double totalIncome;
  final double totalExpense;
  final double totalBalance;
  final double todaySpending;
  final int streak;
  final Map<TransactionCategory, double> categoryTotals;

  DashboardData({
    required this.totalIncome,
    required this.totalExpense,
    required this.totalBalance,
    required this.todaySpending,
    required this.streak,
    required this.categoryTotals,
  });
}

final dashboardDataProvider = Provider<AsyncValue<DashboardData>>((ref) {
  final transactionsAsync = ref.watch(transactionsStreamProvider);
  final user = ref.watch(authProvider);

  return transactionsAsync.whenData((transactions) {
    double totalIncome = 0;
    double totalExpense = 0;
    double todaySpending = 0;
    final today = DateTime.now();
    final categoryTotals = <TransactionCategory, double>{};

    for (var tx in transactions) {
      if (tx.type == TransactionType.income) {
        totalIncome += tx.amount;
      } else {
        totalExpense += tx.amount;
        categoryTotals[tx.category] = (categoryTotals[tx.category] ?? 0) + tx.amount;
        
        if (tx.date.year == today.year && 
            tx.date.month == today.month && 
            tx.date.day == today.day) {
          todaySpending += tx.amount;
        }
      }
    }

    final totalBalance = (user?.startingBalance ?? 0) + totalIncome - totalExpense;
    final streak = _calculateStreak(transactions, user?.dailySpendingLimit ?? 0);

    return DashboardData(
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      totalBalance: totalBalance,
      todaySpending: todaySpending,
      streak: streak,
      categoryTotals: categoryTotals,
    );
  });
});

int _calculateStreak(List<Transaction> transactions, double limit) {
  if (transactions.isEmpty || limit <= 0) return 0;
  
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  
  // Group only expenses by day
  final Map<DateTime, double> dailyExpenses = {};
  for (var tx in transactions) {
    if (tx.type == TransactionType.expense) {
      final date = DateTime(tx.date.year, tx.date.month, tx.date.day);
      dailyExpenses[date] = (dailyExpenses[date] ?? 0) + tx.amount;
    }
  }

  int streak = 0;
  DateTime currentCheck = today;

  // Streak logic: Count consecutive days (starting today) where spending was <= limit
  // Note: We include today as long as the user is currently under the limit.
  while (true) {
    final dailySpent = dailyExpenses[currentCheck] ?? 0;
    if (dailySpent <= limit) {
      // If we have no transactions for a very old date, we don't count it as a "streak"
      // unless there was at least one transaction on or before that date.
      // However, for simplicity in a personal finance app, we usually count "empty" days as "under budget"
      // as long as the user has actually started using the app.
      streak++;
      currentCheck = currentCheck.subtract(const Duration(days: 1));
    } else {
      // User went over budget on this day
      break;
    }
    
    // Safety break to prevent infinite loops (max 1 year streak check)
    if (streak > 365) break;
  }

  return streak;
}
