import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:personal_finance/core/theme/app_theme.dart';
import 'package:personal_finance/core/constants/app_constants.dart';
import 'package:personal_finance/features/onboarding/onboarding_screen.dart';
import 'package:personal_finance/core/theme/theme_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:personal_finance/features/auth/auth_gate.dart';
import 'package:personal_finance/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  final prefs = await SharedPreferences.getInstance();
  final showOnboarding = !(prefs.getBool(AppConstants.onboardingCompletedKey) ?? false);

  runApp(
    ProviderScope(
      child: MyApp(showOnboarding: showOnboarding),
    ),
  );
}

class MyApp extends ConsumerWidget {
  final bool showOnboarding;
  const MyApp({super.key, required this.showOnboarding});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: child,
      ),
      child: showOnboarding ? const OnboardingScreen() : const AuthGate(),
    );
  }
}
