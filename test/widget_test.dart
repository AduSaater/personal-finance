
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finance/features/onboarding/onboarding_screen.dart';
import 'package:personal_finance/main.dart';

void main() {
  testWidgets('App basic smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: OnboardingScreen(),
      ),
    );

    expect(find.byType(MyApp), findsOneWidget);
  });
}
