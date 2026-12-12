import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cricscore/core/constants/app_theme.dart';
import 'package:cricscore/features/local_match/local_hub_screen.dart';

void main() {
  testWidgets('LocalHubScreen displays Create Match and Join Match tabs',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const LocalHubScreen(),
      ),
    );

    // Verify Tab titles exist
    expect(find.text('Create Match'), findsOneWidget);
    expect(find.text('Join Match'), findsOneWidget);

    // Verify initial Create Match tab content
    expect(find.text('New Local Match'), findsOneWidget);
    expect(find.text('MATCH BROADCAST CODE'), findsOneWidget);
    expect(find.text('Team 1 (Batting 1st)'), findsOneWidget);
    expect(find.text('Team 2 (Bowling 1st)'), findsOneWidget);
    expect(find.text('Proceed to Squad & Toss →'), findsOneWidget);

    // Switch to Join Match tab
    await tester.tap(find.text('Join Match'));
    await tester.pumpAndSettle();

    // Verify Join Match tab content
    expect(find.text('Spectate Live Match'), findsOneWidget);
    expect(find.text('6-Digit Match Code'), findsOneWidget);
    expect(find.text('Watch Live Match →'), findsOneWidget);
    expect(find.text('LIVE LOCAL MATCHES'), findsOneWidget);
  });

  testWidgets('Join match shows error on invalid code length',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const LocalHubScreen(initialTabIndex: 1),
      ),
    );

    await tester.pumpAndSettle();

    // Tap Watch Live Match without entering code
    await tester.tap(find.text('Watch Live Match →'));
    await tester.pumpAndSettle();

    // Expect validation message
    expect(find.text('Please enter a valid match code'), findsOneWidget);
  });
}

