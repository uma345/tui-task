// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder cityField(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
  description: 'city field labelled "$label"',
);

Finder citySuggestion(String city) =>
    find.descendant(of: find.byType(ListView), matching: find.text(city));

Finder get searchButton =>
    find.widgetWithText(FilledButton, 'Find cheapest journey');

Future<void> pickCity(
  WidgetTester tester, {
  required String field,
  required String query,
  required String city,
}) async {
  final input = cityField(field);
  await tester.ensureVisible(input);
  await tester.enterText(input, query);
  await tester.pumpAndSettle();
  final suggestion = citySuggestion(city);
  expect(suggestion, findsOneWidget);
  await tester.tap(suggestion);
  await tester.pumpAndSettle();
}
