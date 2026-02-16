import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novastore_mini_catalog/main.dart';

void main() {
  testWidgets('App bootstrap renders loading indicator first', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NovaStoreBootstrap());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
