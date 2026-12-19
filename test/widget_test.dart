// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:weather_forcast/main.dart';
import 'package:weather_forcast/widgets/skycast_bottom_navigation.dart';

void main() {
  testWidgets('SkyCast app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const SkyCastApp());
    expect(find.byType(GetMaterialApp), findsOneWidget);
  });

  testWidgets('bottom navigation exposes and selects each destination', (
    WidgetTester tester,
  ) async {
    var selectedIndex = -1;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: SkyCastBottomNavigation(
            selectedIndex: 0,
            onSelected: (index) => selectedIndex = index,
          ),
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Forecast'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Forecast'));
    expect(selectedIndex, 1);
  });
}
