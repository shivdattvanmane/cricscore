/// CricScore Production — Widget Tests
/// Smoke tests for core widgets and screens.

import 'package:flutter_test/flutter_test.dart';
import 'package:cricscore/app.dart';
import 'package:cricscore/features/splash/splash_screen.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CricScoreApp(envValid: true));
    expect(find.byType(SplashScreen), findsOneWidget);
  });

  testWidgets('App shows setup screen when env invalid', (WidgetTester tester) async {
    await tester.pumpWidget(const CricScoreApp(envValid: false, envError: 'Missing config'));
    expect(find.text('Configuration Missing'), findsOneWidget);
  });
}
