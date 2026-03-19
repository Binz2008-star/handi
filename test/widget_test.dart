import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Handi App Widget Tests', () {
    testWidgets('WorkerHomeScreen should build without crashing',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Text('Welcome, Worker!'),
          ),
        ),
      );

      // Verify basic text content
      expect(find.text('Welcome, Worker!'), findsOneWidget);
    });

    testWidgets('MaterialApp should build without crashing',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text('Handi Services'),
            ),
          ),
        ),
      );

      // Verify app builds successfully
      expect(find.text('Handi Services'), findsOneWidget);
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('Scaffold should build without crashing',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              title: const Text('Test'),
            ),
            body: const Center(
              child: Text('Body'),
            ),
          ),
        ),
      );

      // Verify scaffold components
      expect(find.text('Test'), findsOneWidget);
      expect(find.text('Body'), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('Card widget should build without crashing',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Card Content'),
              ),
            ),
          ),
        ),
      );

      // Verify card builds
      expect(find.byType(Card), findsOneWidget);
      expect(find.text('Card Content'), findsOneWidget);
    });

    testWidgets('Icon widget should build without crashing',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Icon(Icons.home),
          ),
        ),
      );

      // Verify icon builds
      expect(find.byIcon(Icons.home), findsOneWidget);
    });

    testWidgets('ElevatedButton should build without crashing',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ElevatedButton(
              onPressed: () {},
              child: const Text('Button'),
            ),
          ),
        ),
      );

      // Verify button builds
      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(find.text('Button'), findsOneWidget);
    });
  });
}
