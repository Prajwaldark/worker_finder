import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:worker_finder/main.dart';

void main() {
  testWidgets('App renders login page', (WidgetTester tester) async {
    await tester.pumpWidget(const WorkerFinderApp());
    await tester.pumpAndSettle();

    expect(find.text('Worker Finder'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}