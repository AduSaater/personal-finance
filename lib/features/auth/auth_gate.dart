import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finance/core/widgets/main_shell.dart';
import 'package:personal_finance/features/auth/auth_provider.dart';
import 'package:personal_finance/features/auth/login_screen.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (user) {
        if (user == null) {
          return const LoginScreen();
        }
        
        // If authenticated, check if profiles are loaded
        final profile = ref.watch(authProvider);
        if (profile == null) {
          // If no profile exists yet, they might need onboarding or we're loading
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return const MainShell();
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Scaffold(
        body: Center(child: Text('Error: $err')),
      ),
    );
  }
}
