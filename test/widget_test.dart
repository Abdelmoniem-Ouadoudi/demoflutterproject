import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:demoflutterproject/main.dart';

Future<void> openCalculs(WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  await tester.tap(find.byIcon(Icons.menu));
  await tester.pumpAndSettle();
  await tester.tap(find.descendant(
      of: find.byType(Drawer), matching: find.text('Calculs')));
  await tester.pumpAndSettle();
}

Future<void> calculate(
    WidgetTester tester, String x, String y, String op) async {
  await tester.enterText(find.byType(TextField).at(0), x);
  await tester.enterText(find.byType(TextField).at(1), y);
  await tester.tap(find.widgetWithText(FilledButton, op));
  await tester.pump();
}

void main() {
  testWidgets('the four operations', (tester) async {
    await openCalculs(tester);
    for (final (x, y, op, expected) in [
      ('6', '4', '+', '10'),
      ('6', '4', '-', '2'),
      ('6', '4', '/', '1.5'),
      ('6', '4', '*', '24'),
      ('2,5', '1', '+', '3.5'),
      ('', '', '+', '0'),
    ]) {
      await calculate(tester, x, y, op);
      expect(find.text(expected), findsOneWidget);
    }
  });

  testWidgets('round button brings the result to Home', (tester) async {
    await openCalculs(tester);
    await calculate(tester, '6', '4', '+');
    await tester.tap(find.widgetWithIcon(FloatingActionButton, Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Hello Dear Student!!!'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
  });

  testWidgets('small button goes back without the result', (tester) async {
    await openCalculs(tester);
    await calculate(tester, '6', '4', '+');
    await tester.tap(find.widgetWithIcon(TextButton, Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.text('10'), findsNothing);
  });

  testWidgets('drawer opens Home 1', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
      of: find.byType(Drawer), matching: find.text('Home 1')));
    await tester.pumpAndSettle();
    expect(find.text('Home 1'), findsNWidgets(2));
  });
}
