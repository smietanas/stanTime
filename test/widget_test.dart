// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stan_time/main.dart';
import 'package:stan_time/models/app_state.dart';

void main() {
  testWidgets('App renders calendar and truck header', (WidgetTester tester) async {
    await tester.pumpWidget(StanTimeApp(initialState: AppState()));

    expect(find.text(appName), findsWidgets);
    expect(find.byIcon(Icons.local_shipping), findsOneWidget);
    expect(find.byIcon(Icons.beach_access), findsNothing);
  });
}
