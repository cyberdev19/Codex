import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ghana_market_flutter/app.dart';

void main() {
  testWidgets('shows the sign in screen before authentication', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: GhanaMarketApp()));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Makola Live'), findsOneWidget);
    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Create account'), findsOneWidget);
  });
}
