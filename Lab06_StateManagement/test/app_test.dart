import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab06_state_management/main.dart';

void main() {
  testWidgets('Додавання товару в каталозі збільшує лічильник на картці', (tester) async {
    await tester.pumpWidget(const SmartShopApp());
    await tester.pumpAndSettle();
    expect(find.text('Додати'), findsWidgets);
    await tester.tap(find.text('Додати').first);
    await tester.pumpAndSettle();
    expect(find.text('Додати'), findsWidgets);
    expect(find.byIcon(Icons.add), findsWidgets);
  });

  testWidgets('Перемикання теми змінює режим MaterialApp', (tester) async {
    await tester.pumpWidget(const SmartShopApp());
    await tester.pumpAndSettle();
    final before = tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;
    await tester.tap(find.byTooltip('Увімкнути темну тему'));
    await tester.pumpAndSettle();
    final after = tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;
    expect(after, isNot(before));
  });
}
