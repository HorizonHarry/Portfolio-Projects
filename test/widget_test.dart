import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arbitrage_hunter/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ArbitrageHunterApp());

    // Verify that the title exists
    expect(find.text('Arbitrage Hunter'), findsOneWidget);
  });
}
