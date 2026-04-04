import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:personal_finance/core/theme/app_theme.dart';

class ChallengeSection extends StatelessWidget {
  final double todaySpending;
  final double limit;
  final int streak;
  final String symbol;
  final VoidCallback? onTap;

  const ChallengeSection({
    super.key,
    required this.todaySpending,
    required this.limit,
    required this.streak,
    required this.symbol,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (todaySpending / limit).clamp(0.0, 1.0);
    final isOverLimit = todaySpending > limit;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        splashColor: AppTheme.primaryColor.withOpacity(0.1),
        highlightColor: AppTheme.primaryColor.withOpacity(0.05),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primaryColor.withOpacity(0.05), AppTheme.primaryColor.withOpacity(0.1)],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppTheme.primaryColor.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 70,
                    height: 70,
                    child: CircularProgressIndicator(
                      value: percentage,
                      strokeWidth: 8,
                      backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation(isOverLimit ? AppTheme.accentColor : AppTheme.primaryColor),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Text(
                    '${(percentage * 100).toStringAsFixed(0)}%',
                    style: TextStyle(fontWeight: FontWeight.bold, color: isOverLimit ? AppTheme.accentColor : AppTheme.primaryColor),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('Daily Budget', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.getBodyColor(context))),
                        const SizedBox(width: 6),
                        Icon(Icons.add_circle_outline_rounded, size: 14, color: AppTheme.primaryColor.withOpacity(0.6)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isOverLimit ? 'Budget exceeded!' : 'You have $symbol${(limit - todaySpending).toStringAsFixed(0)} left today',
                      style: TextStyle(color: isOverLimit ? AppTheme.accentColor : AppTheme.getMutedColor(context), fontSize: 13),
                    ),
                  ],
                ),
              ),
              _buildStreakBadge(streak),
            ],
          ),
        ),
      ),
    ).animate().fadeIn().slideX(begin: 0.1);
  }

  Widget _buildStreakBadge(int streak) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.fireplace_rounded, color: Colors.orange, size: 18),
          const SizedBox(width: 4),
          Text(
            '$streak',
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
          ),
        ],
      ),
    );
  }
}
