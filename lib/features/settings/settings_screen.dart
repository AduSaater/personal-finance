import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:personal_finance/core/theme/app_theme.dart';
import 'package:personal_finance/core/theme/theme_provider.dart';
import 'package:personal_finance/features/auth/auth_provider.dart';
import 'package:personal_finance/models/user_model.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final user = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp)),
        centerTitle: true,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
        children: [
          _buildProfileHeader(context, ref, user),
          const SizedBox(height: 48),
          _buildSectionHeader(context, 'PREFERENCES'),
          _buildSettingsCard(context, [
            _buildToggleTile(
              'Dark Mode',
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              isDark,
              (val) => ref.read(themeProvider.notifier).toggleTheme(),
            ),
            _buildActionTile(
              context,
              'Daily Spending Limit',
              Icons.speed_rounded,
              AppTheme.primaryColor,
              () {
                if (user != null) {
                  _showDailyLimitDialog(context, ref, user);
                }
              },
              value: user?.dailySpendingLimit != null 
                  ? '${user!.currencySymbol}${user.dailySpendingLimit!.toStringAsFixed(0)}' 
                  : 'Not Set',
            ),
            _buildActionTile(
              context,
              'Currency',
              Icons.payments_outlined,
              AppTheme.primaryColor,
              () {
                if (user != null) {
                  _showCurrencyDialog(context, ref, user);
                }
              },
              value: '${user?.currencySymbol} (${user?.currencyCode})',
            ),
          ]),
          const SizedBox(height: 32),
          _buildSectionHeader(context, 'ACCOUNT'),
          _buildSettingsCard(context, [
            _buildActionTile(
              context,
              'Logout',
              Icons.logout_rounded,
              AppTheme.accentColor,
              () => _showLogoutDialog(context, ref),
            ),
          ]),
          const SizedBox(height: 32),
          _buildSectionHeader(context, 'ABOUT'),
          _buildSettingsCard(context, [
            _buildInfoTile(context, 'Version', '1.0.0', Icons.rocket_launch_outlined),
            _buildInfoTile(context, 'Developer', 'Jeremiah Adu', Icons.auto_awesome_rounded),
          ]),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: EdgeInsets.only(left: 4.w, bottom: 12.h),
      child: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 12.sp,
          letterSpacing: 1.2,
          color: AppTheme.getMutedColor(context),
        ),
      ),
    );
  }

  Widget _buildSettingsCard(BuildContext context, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: Colors.black.withOpacity(0.04)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildProfileHeader(BuildContext context, WidgetRef ref, UserProfile? user) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 110.w,
              height: 110.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.primaryGradient,
              ),
            ),
            Container(
              width: 100.w,
              height: 100.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).cardColor,
              ),
              child: const Icon(Icons.person_rounded, size: 60, color: AppTheme.primaryColor),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              user?.name ?? 'Guest User',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.getBodyColor(context)),
            ),
            IconButton(
              icon: Icon(Icons.edit_rounded, color: AppTheme.getMutedColor(context), size: 18),
              onPressed: () {
                if (user != null) {
                  _showNameDialog(context, ref, user);
                }
              },
            ),
          ],
        ),
        Text(
          user?.email ?? 'user@personalfinance.com',
          style: TextStyle(color: AppTheme.getMutedColor(context), fontSize: 14),
        ),
      ],
    );
  }

  void _showNameDialog(BuildContext context, WidgetRef ref, UserProfile user) {
    final controller = TextEditingController(text: user.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Update Name', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.getBodyColor(context))),
        content: TextField(
          controller: controller,
          style: TextStyle(color: AppTheme.getBodyColor(context)),
          decoration: InputDecoration(
            hintText: 'Your Display Name',
            filled: true,
            fillColor: AppTheme.primaryColor.withOpacity(0.1),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                final updatedUser = user.copyWith(name: controller.text);
                ref.read(authProvider.notifier).updateProfile(updatedUser);
              }
              Navigator.pop(context);
            },
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showCurrencyDialog(BuildContext context, WidgetRef ref, UserProfile user) {
    // A simple predefined list for demonstration
    final List<Map<String, String>> currencies = [
      {'code': 'USD', 'symbol': '\$'},
      {'code': 'EUR', 'symbol': '€'},
      {'code': 'GBP', 'symbol': '£'},
      {'code': 'NGN', 'symbol': '₦'},
      {'code': 'INR', 'symbol': '₹'},
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Select Currency', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.getBodyColor(context))),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: currencies.length,
            itemBuilder: (context, index) {
              final currency = currencies[index];
              return ListTile(
                title: Text('${currency['code']} (${currency['symbol']})'),
                onTap: () {
                  final updatedUser = user.copyWith(
                    currencyCode: currency['code'],
                    currencySymbol: currency['symbol'],
                  );
                  ref.read(authProvider.notifier).updateProfile(updatedUser);
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildToggleTile(String title, IconData icon, bool value, ValueChanged<bool> onChanged) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(color: AppTheme.primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10.r)),
        child: Icon(icon, color: AppTheme.primaryColor, size: 20.sp),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15.sp)),
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildInfoTile(BuildContext context, String title, String value, IconData icon) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(color: AppTheme.primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10.r)),
        child: Icon(icon, color: AppTheme.primaryColor, size: 20.sp),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15.sp, color: AppTheme.getBodyColor(context))),
      trailing: Text(value, style: TextStyle(color: AppTheme.getMutedColor(context), fontWeight: FontWeight.bold, fontSize: 13.sp)),
    );
  }

  Widget _buildActionTile(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap, {String? value}) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10.r)),
        child: Icon(icon, color: color, size: 20.sp),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15.sp, color: AppTheme.getBodyColor(context))),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            Text(value, style: TextStyle(color: AppTheme.getMutedColor(context), fontWeight: FontWeight.bold, fontSize: 13.sp)),
          SizedBox(width: 8.w),
          Icon(Icons.chevron_right_rounded, color: AppTheme.getMutedColor(context).withOpacity(0.5), size: 20.sp),
        ],
      ),
      onTap: onTap,
    );
  }

  void _showDailyLimitDialog(BuildContext context, WidgetRef ref, UserProfile user) {
    final controller = TextEditingController(text: user.dailySpendingLimit?.toStringAsFixed(0) ?? '');
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Daily Spending Limit', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.getBodyColor(context))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Set a daily budget to stay on track with your saving goals.',
              style: TextStyle(color: AppTheme.getMutedColor(context)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              style: TextStyle(color: AppTheme.getBodyColor(context)),
              decoration: InputDecoration(
                prefixText: user.currencySymbol,
                prefixStyle: TextStyle(color: AppTheme.getBodyColor(context)),
                hintText: 'e.g. 500',
                hintStyle: TextStyle(color: AppTheme.getMutedColor(context).withOpacity(0.5)),
                filled: true,
                fillColor: AppTheme.primaryColor.withOpacity(0.1),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final limit = double.tryParse(controller.text);
              final updatedUser = user.copyWith(dailySpendingLimit: limit);
              ref.read(authProvider.notifier).updateProfile(updatedUser);
              Navigator.pop(context);
            },
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to logout? All local data will be preserved but you\'ll need to sign back in.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: const Text('Logout', style: TextStyle(color: AppTheme.accentColor, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
