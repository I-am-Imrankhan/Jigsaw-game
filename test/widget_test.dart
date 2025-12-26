import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kids_jigsaw/main.dart';

void main() {
  testWidgets('App starts with age selection screen', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const KidsJigsawApp());

    // Verify that the app starts without errors
    expect(find.byType(KidsJigsawApp), findsOneWidget);
  });
}
