import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:personal_finance/core/theme/app_theme.dart';
import 'package:personal_finance/core/widgets/app_section_header.dart';
import 'package:personal_finance/core/widgets/dashboard/goal_card.dart';
import 'package:personal_finance/features/dashboard/providers/dashboard_provider.dart';
import 'package:personal_finance/features/dashboard/ui/widgets/dashboard_app_bar.dart';
import 'package:personal_finance/features/dashboard/ui/widgets/metric_grid.dart';
import 'package:personal_finance/features/dashboard/ui/widgets/challenge_section.dart';
import 'package:personal_finance/features/dashboard/ui/widgets/weekly_trend_chart.dart';
import 'package:personal_finance/features/dashboard/ui/widgets/category_breakdown.dart';
import 'package:personal_finance/features/dashboard/ui/widgets/recent_activity.dart';
import 'package:personal_finance/features/transactions/add_transaction_screen.dart';
import 'package:personal_finance/features/transactions/history_screen.dart';
import 'package:personal_finance/features/transactions/transaction_repository.dart';
import 'package:personal_finance/features/insights/insights_screen.dart';
import 'package:personal_finance/features/goals/goals_screen.dart';
import 'package:personal_finance/features/goals/goal_repository.dart';
import 'package:personal_finance/features/auth/auth_provider.dart';
import 'package:personal_finance/models/transaction_enums.dart';
import 'package:personal_finance/models/transaction_model.dart';
import 'package:personal_finance/core/widgets/dashboard/quick_spend_dialog.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardDataProvider);
    final goalsAsync = ref.watch(goalsStreamProvider);
    final user = ref.watch(authProvider);
    final currencySymbol = user?.currencySymbol ?? '₹';

    return Scaffold(
      body: dashboardAsync.when(
        data: (data) => goalsAsync.when(
          data: (goals) => CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              DashboardAppBar(
                user: user,
                balance: data.totalBalance,
                symbol: currencySymbol,
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      MetricGrid(
                        income: data.totalIncome,
                        expense: data.totalExpense,
                        symbol: currencySymbol,
                      ),
                      if (user?.dailySpendingLimit != null) ...[
                        const SizedBox(height: 32),
                        const AppSectionHeader(title: 'Challenges'),
                        const SizedBox(height: 16),
                        ChallengeSection(
                          todaySpending: data.todaySpending,
                          limit: user!.dailySpendingLimit!,
                          streak: data.streak,
                          symbol: currencySymbol,
                          onTap: () => _showQuickSpendDialog(context, ref, currencySymbol),
                        ),
                      ],
                      const SizedBox(height: 32),
                      AppSectionHeader(
                        title: 'Weekly Trend',
                        onSeeAll: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const InsightsScreen()),
                        ),
                      ),
                      const SizedBox(height: 16),

                      ref.watch(transactionsStreamProvider).when(
                        data: (txs) => WeeklyTrendChart(transactions: txs),
                        loading: () => const SizedBox(height: 200),
                        error: (_, __) => const SizedBox(),
                      ),
                      const SizedBox(height: 32),
                      AppSectionHeader(
                        title: 'Top Categories',
                        onSeeAll: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const InsightsScreen()),
                        ),
                      ),
                      const SizedBox(height: 16),
                      CategoryBreakdown(
                        totals: data.categoryTotals,
                        totalAll: data.totalExpense,
                        symbol: currencySymbol,
                      ),
                      const SizedBox(height: 32),
                      AppSectionHeader(
                        title: 'Savings Progress',
                        onSeeAll: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const GoalsScreen()),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (goals.isNotEmpty)
                        GoalPreviewCard(
                          title: goals.first.title,
                          target: goals.first.targetAmount,
                          current: goals.first.currentAmount,
                          currencySymbol: currencySymbol,
                        ).animate().fadeIn(delay: 200.ms)
                      else
                        _buildEmptyGoalPlaceholder(context),
                      const SizedBox(height: 32),
                      AppSectionHeader(
                        title: 'Recent Activity',
                        onSeeAll: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const HistoryScreen()),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ref.watch(transactionsStreamProvider).when(
                        data: (txs) => RecentActivityList(transactions: txs, user: user),
                        loading: () => const SizedBox(),
                        error: (_, __) => const SizedBox(),
                      ),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'dashboard_fab',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
        },
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Entry'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ).animate().scale(delay: 400.ms, curve: Curves.easeOutBack),
    );
  }

  Widget _buildEmptyGoalPlaceholder(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.flag_outlined, color: AppTheme.getMutedColor(context), size: 20),
          const SizedBox(width: 12),
          Text(
            'No active goals. Set one today!',
            style: TextStyle(color: AppTheme.getMutedColor(context), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  void _showQuickSpendDialog(BuildContext context, WidgetRef ref, String symbol) {
    showDialog(
      context: context,
      builder: (context) => QuickSpendDialog(
        symbol: symbol,
        onSave: (amount) async {
          final repo = ref.read(transactionRepositoryProvider);
          final tx = Transaction(
            id: '',
            amount: amount,
            type: TransactionType.expense,
            category: TransactionCategory.food, // Default for quick entry
            date: DateTime.now(),
            note: 'Daily Spend',
          );
          await repo.addTransaction(tx);
        },
      ),
    );
  }
}
