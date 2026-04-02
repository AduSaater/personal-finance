import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:personal_finance/core/theme/app_theme.dart';
import 'package:personal_finance/features/dashboard/ui/dashboard_screen.dart';
import 'package:personal_finance/features/transactions/history_screen.dart';
import 'package:personal_finance/features/insights/insights_screen.dart';
import 'package:personal_finance/features/goals/goals_screen.dart';

final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(bottomNavIndexProvider);

    final List<Widget> screens = [
      const DashboardScreen(),
      const HistoryScreen(),
      const InsightsScreen(),
      const GoalsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (index) => ref.read(bottomNavIndexProvider.notifier).state = index,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Theme.of(context).cardColor,
          selectedItemColor: AppTheme.primaryColor,
          unselectedItemColor: AppTheme.getMutedColor(context),
          selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.sp),
          unselectedLabelStyle: TextStyle(fontSize: 12.sp),
          iconSize: 24.sp,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.receipt_long_rounded), label: 'History'),
            BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Insights'),
            BottomNavigationBarItem(icon: Icon(Icons.flag_rounded), label: 'Goals'),
          ],
        ),
      ),
    );
  }
}
