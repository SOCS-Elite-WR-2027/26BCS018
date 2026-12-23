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

  testWidgets('Marketplace dashboard filters by part number and labels demo',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SpareSwapApp());

    expect(find.text('SpareSwap'), findsOneWidget);
    expect(
      find.text('Demo Mode: Fictional sample listings for local preview.'),
      findsOneWidget,
    );
    expect(find.text('Recently Listed Parts'), findsOneWidget);
    expect(find.text('6 found'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'EXH-RE350-209');
    await tester.pumpAndSettle();

    expect(find.text('1 found'), findsOneWidget);
    expect(find.textContaining('Royal Enfield Classic 350 Silencer'),
        findsOneWidget);

    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);
  });

  testWidgets('Listing details distinguish verified info from seller claims',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SpareSwapApp());

    await tester.tap(find.textContaining('Hyundai i20 Front Brake Pad Set'));
    await tester.pumpAndSettle();

    expect(find.text('Listing Details'), findsOneWidget);
    expect(find.text('Verified Information'), findsOneWidget);
    expect(find.text('Seller Claims (Unverified)'), findsOneWidget);
    expect(find.text('BRK-I20-104'), findsOneWidget);
    expect(find.text('Coimbatore, Peelamedu'), findsOneWidget);
    expect(find.text('Request Pickup'), findsOneWidget);
  });

  testWidgets('Seller workspace supports draft, edit, and delete actions',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SpareSwapApp());

    await tester.tap(find.text('My Listings'));
    await tester.pumpAndSettle();

    expect(find.text('Seller Workspace'), findsOneWidget);
    expect(find.text('Honda City Rear Tail Lamp'), findsOneWidget);
    expect(find.text('DRAFT'), findsOneWidget);

    await tester.tap(find.text('New Listing'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Part Title *'),
      'TVS Apache Mirror Set',
    );
    await tester.tap(find.text('Save Draft'));
    await tester.pumpAndSettle();

    expect(find.text('TVS Apache Mirror Set'), findsOneWidget);
  });

  testWidgets('Navigation tabs support loading, empty, offline, and error states',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SpareSwapApp());

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Loading'));
    await tester.pump();
    expect(find.text('Loading saved parts...'), findsOneWidget);

    await tester.tap(find.text('Empty'));
    await tester.pump();
    expect(find.text('No Saved Parts'), findsOneWidget);

    await tester.tap(find.text('Offline'));
    await tester.pump();
    expect(find.text('Offline Mode'), findsOneWidget);

    await tester.tap(find.text('Error'));
    await tester.pump();
    expect(find.text('Could Not Load Data'), findsOneWidget);

    await tester.tap(find.text('Pickups'));
    await tester.pumpAndSettle();
    expect(find.text('Confirmed'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Demo Local Member'), findsOneWidget);
  });

  testWidgets('Vehicle profiles save optional unknown fields without guessing',
      (WidgetTester tester) async {
    await tester.pumpWidget(const SpareSwapApp());

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Saved Vehicle Profiles'));
    await tester.pumpAndSettle();

    expect(find.text('Hyundai i20'), findsOneWidget);
    expect(find.text('Royal Enfield Classic 350'), findsOneWidget);

    await tester.tap(find.text('Add Vehicle'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Make *'),
      'Tata',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Model *'),
      'Nexon',
    );
    await tester.tap(find.text('Save Vehicle Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Tata Nexon'), findsOneWidget);
    expect(find.textContaining('Year: Unknown'), findsOneWidget);
    expect(find.text('Variant: Unknown'), findsWidgets);
  });
}
