import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:personal_finance/core/theme/app_theme.dart';
import 'package:personal_finance/models/user_model.dart';
import 'package:personal_finance/core/widgets/dashboard/summary_cards.dart';
import 'package:personal_finance/features/settings/settings_screen.dart';

class DashboardAppBar extends StatelessWidget {
  final UserProfile? user;
  final double balance;
  final String symbol;

  const DashboardAppBar({
    super.key,
    required this.user,
    required this.balance,
    required this.symbol,
  });

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning,';
    if (hour < 17) return 'Good Afternoon,';
    return 'Good Evening,';
  }

  @override
  Widget build(BuildContext context) {
    final firstName = user?.name.split(' ').first ?? 'User';
    final statusBarHeight = MediaQuery.of(context).padding.top;
    // Content: 20 top pad + greeting row (~62) + 24 spacing + 220 balanceCard + 20 bottom pad
    final contentHeight = statusBarHeight + 20 + 62 + 24.h + 220.h + 20;

    return SliverAppBar(
      expandedHeight: contentHeight,
      collapsedHeight: 100.h,
      floating: false,
      pinned: true,
      elevation: 0,
      backgroundColor: AppTheme.primaryColor,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                top: 40,
                child: CircleAvatar(
                  radius: 100,
                  backgroundColor: Colors.white.withOpacity(0.05),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _greeting,
                                style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14.sp),
                              ),
                              Text(
                                firstName,
                                style: TextStyle(color: Colors.white, fontSize: 24.sp, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                            child: Hero(
                              tag: 'profile_pic',
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                                ),
                                child: const CircleAvatar(
                                  radius: 20,
                                  backgroundColor: Colors.white24,
                                  child: Icon(Icons.person_rounded, color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 24.h),
                      BalanceCard(
                        balance: balance,
                        income: 0, // Not used in this layout
                        expense: 0, // Not used in this layout
                        currencySymbol: symbol,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        titlePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        title: null, 
      ),
    );
  }
}
