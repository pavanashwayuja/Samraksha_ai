import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:samraksha_ai/main.dart'; // Make sure this matches your project name

void main() {
  testWidgets('Samraksha App loads and shows map', (WidgetTester tester) async {
    await tester.pumpWidget(const SamrakshaApp());

    // Check app bar title
    expect(find.text('Samraksha AI'), findsOneWidget);

    // Initially should show loading indicator
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Note: Full map testing is complex due to Google Maps plugin
    // You can add more tests later for SOS button etc.
  });

  testWidgets('SOS button is present', (WidgetTester tester) async {
    await tester.pumpWidget(const SamrakshaApp());
    expect(find.text('SOS'), findsOneWidget);
  });
}