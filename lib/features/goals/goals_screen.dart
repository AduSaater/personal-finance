import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:personal_finance/core/theme/app_theme.dart';
import 'package:personal_finance/core/constants/app_constants.dart';
import 'package:personal_finance/models/goal_model.dart';
import 'package:personal_finance/features/goals/goal_repository.dart';
import 'package:personal_finance/core/widgets/dashboard/goal_card.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:personal_finance/features/auth/auth_provider.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(goalsStreamProvider);
    final user = ref.watch(authProvider);
    final currencySymbol = user?.currencySymbol ?? AppConstants.currencySymbol;

    return Scaffold(
      appBar: AppBar(
        title: Text('Savings Goals', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: goalsAsync.when(
        data: (goals) => _buildGoalsList(context, goals, ref, currencySymbol),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'goals_fab',
        onPressed: () => _showAddGoalSheet(context, ref, currencySymbol),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text('Add Goal', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      ),
    );
  }

  Widget _buildGoalsList(BuildContext context, List<Goal> goals, WidgetRef ref, String currencySymbol) {
    if (goals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.flag_outlined, size: 64.sp, color: AppTheme.getMutedColor(context).withOpacity(0.3)),
            SizedBox(height: 16.h),
            Text('No goals set yet.', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16.sp, color: AppTheme.getBodyColor(context))),
            Text('Start saving for something special!', style: TextStyle(fontSize: 13.sp, color: AppTheme.getMutedColor(context))),
          ],
        ),
      );
    }

    final totalTarget = goals.fold<double>(0, (sum, g) => sum + g.targetAmount);
    final totalCurrent = goals.fold<double>(0, (sum, g) => sum + g.currentAmount);
    final totalProgress = (totalCurrent / totalTarget).clamp(0.0, 1.0);

    return ListView(
      padding: EdgeInsets.all(20.w),
      children: [
        _buildTotalSavingsCard(totalCurrent, totalTarget, totalProgress, currencySymbol),
        SizedBox(height: 32.h),
        Text(
          'Active Goals',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: AppTheme.getBodyColor(context)),
        ),
        SizedBox(height: 16.h),
        ...goals.asMap().entries.map((entry) {
          final index = entry.key;
          final goal = entry.value;
          return Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: Dismissible(
              key: Key('goal_${goal.id}'),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: EdgeInsets.only(right: 20.w),
                decoration: BoxDecoration(color: AppTheme.accentColor.withOpacity(0.1), borderRadius: BorderRadius.circular(24.r)),
                child: const Icon(Icons.delete_outline, color: AppTheme.accentColor),
              ),
              onDismissed: (_) => ref.read(goalRepositoryProvider).deleteGoal(goal.id),
              child: InkWell(
                onTap: () => _showUpdateProgressDialog(context, goal, ref, currencySymbol),
                borderRadius: BorderRadius.circular(28.r),
                child: GoalPreviewCard(
                  title: goal.title,
                  target: goal.targetAmount,
                  current: goal.currentAmount,
                  currencySymbol: currencySymbol,
                ),
              ),
            ),
          ).animate().fadeIn(delay: (index * 100).ms).slideY(begin: 0.1);
        }).toList(),
        SizedBox(height: 80.h),
      ],
    );
  }

  Widget _buildTotalSavingsCard(double current, double target, double progress, String symbol) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        gradient: AppTheme.secondaryGradient,
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: AppTheme.secondaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Savings',
            style: TextStyle(color: Colors.white70, fontSize: 16.sp, fontWeight: FontWeight.w500),
          ),
          SizedBox(height: 8.h),
          Text(
            '$symbol${current.toStringAsFixed(0)}',
            style: TextStyle(color: Colors.white, fontSize: 36.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 24.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Target: $symbol${target.toStringAsFixed(0)}',
                style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.w500),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
              minHeight: 8.h,
            ),
          ),
        ],
      ),
    ).animate().fadeIn().scale();
  }

  void _showAddGoalSheet(BuildContext context, WidgetRef ref, String currencySymbol) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 30));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, MediaQuery.of(context).viewInsets.bottom + 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('New Savings Goal', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold)),
            SizedBox(height: 24.h),
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: 'Goal Title',
                prefixIcon: const Icon(Icons.title_rounded),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r)),
              ),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Target Amount',
                prefixIcon: Padding(
                  padding: EdgeInsets.all(12.w),
                  child: Text(currencySymbol, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r)),
              ),
            ),
            SizedBox(height: 24.h),
            SizedBox(
              width: double.infinity,
              height: 56.h,
              child: ElevatedButton(
                onPressed: () {
                  if (titleController.text.isEmpty || amountController.text.isEmpty) return;
                  final goal = Goal(
                    id: '',
                    title: titleController.text,
                    targetAmount: double.parse(amountController.text),
                    currentAmount: 0,
                    targetDate: selectedDate,
                  );
                  ref.read(goalRepositoryProvider).addGoal(goal);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                ),
                child: Text('Create Goal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showUpdateProgressDialog(BuildContext context, Goal goal, WidgetRef ref, String currencySymbol) {
    final progressController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update ${goal.title} Progress'),
        content: TextField(
          controller: progressController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Additional Savings',
            prefixText: currencySymbol,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (progressController.text.isNotEmpty) {
                final updatedAmount = goal.currentAmount + double.parse(progressController.text);
                final updatedGoal = goal.copyWith(currentAmount: updatedAmount);
                ref.read(goalRepositoryProvider).updateGoal(updatedGoal);
              }
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}
