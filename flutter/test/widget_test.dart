import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App widget test placeholder', (WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    expect(true, isTrue);
  });
}