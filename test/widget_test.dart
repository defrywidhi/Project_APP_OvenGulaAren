import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_app_gulaaren/main.dart';
// import 'package:project_app_gulaaren/Dashboard/utama.dart';

void main() {
  testWidgets('OvenAppMain loads and dashboard navigates', (
    WidgetTester tester,
  ) async {
    // Build the app
    await tester.pumpWidget(const OvenAppMain());

    // Verify home page content
    expect(find.text('Selamat datang di Oven Gula Aren!'), findsOneWidget);
    expect(find.text('Buka Dashboard Oven'), findsOneWidget);

    // Tap the "Buka Dashboard Oven" button
    await tester.tap(find.text('Buka Dashboard Oven'));
    await tester.pumpAndSettle(); // Tunggu navigasi selesai

    // Verify that the dashboard screen appears
    expect(find.textContaining('Status Oven'), findsOneWidget);
    expect(find.textContaining('Suhu'), findsOneWidget);

    // Tap Start button on dashboard
    final startButton = find.widgetWithText(ElevatedButton, 'Start');
    expect(startButton, findsOneWidget);
    await tester.tap(startButton);
    await tester.pump();

    // Verify oven is running
    expect(find.textContaining('Status Oven: ON'), findsOneWidget);
  });
}
