import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab07_navigation/main.dart';

void main() {
  testWidgets('Перехід зі списку на екран деталей і назад', (tester) async {
    await tester.pumpWidget(const SmartHomeLabApp());
    await tester.pumpAndSettle();
    expect(find.text('ESP32 Метеостанція Вузлова'), findsWidgets);
    await tester.tap(find.text('ESP32 Метеостанція Вузлова').first);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsNothing);
    await tester.tap(find.byIcon(Icons.arrow_back).first);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('NavigationBar перемикає вкладки', (tester) async {
    await tester.pumpWidget(const SmartHomeLabApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Моніторинг').last);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
