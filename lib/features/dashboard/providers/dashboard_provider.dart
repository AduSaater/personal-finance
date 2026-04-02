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
    final streak = _calculateStreak(transactions);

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

int _calculateStreak(List<Transaction> transactions) {
  if (transactions.isEmpty) return 0;
  
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final Set<DateTime> expenseDates = {};
  
  for (var tx in transactions) {
    if (tx.type == TransactionType.expense) {
      expenseDates.add(DateTime(tx.date.year, tx.date.month, tx.date.day));
    }
  }

  int streak = 0;
  DateTime currentCheck = today;

  while (!expenseDates.contains(currentCheck)) {
    streak++;
    currentCheck = currentCheck.subtract(const Duration(days: 1));
    if (streak > 30) break; 
  }

  return streak;
}
