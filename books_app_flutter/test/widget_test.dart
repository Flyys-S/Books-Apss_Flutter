// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:books_app_flutter/theme/app_theme.dart';

void main() {
  testWidgets('FolioTheme loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FolioTheme.lightTheme,
        home: const Scaffold(
          body: Center(child: Text('Folio Book App')),
        ),
      ),
    );

    expect(find.text('Folio Book App'), findsOneWidget);
  });
}

