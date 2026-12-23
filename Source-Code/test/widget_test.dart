import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spareswap/app.dart';
import 'package:spareswap/utils/currency_formatter.dart';

void main() {
  test('CurrencyFormatter formats Indian Rupees properly', () {
    expect(CurrencyFormatter.formatInr(0), '₹0');
    expect(CurrencyFormatter.formatInr(450), '₹450');
    expect(CurrencyFormatter.formatInr(1850), '₹1,850');
    expect(CurrencyFormatter.formatInr(125000), '₹1,25,000');
  });

  testWidgets('SpareSwap design system preview renders cards and theme toggle',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SpareSwapApp());

    expect(find.text('SpareSwap'), findsOneWidget);
    expect(find.text('₹1,850'), findsOneWidget);
    expect(find.text('₹3,200'), findsOneWidget);
    expect(find.text('No ratings yet'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);
  });
}
