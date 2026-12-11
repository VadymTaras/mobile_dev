import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pr8_greenhouse/main.dart';
import 'package:pr8_greenhouse/services/fake_api.dart';
import 'package:pr8_greenhouse/services/greenhouse_service.dart';

GreenhouseService _svc({double fail = 0, bool empty = false, double sensorFail = 0}) =>
    GreenhouseService(
      api: FakeApi(failureRate: fail, delayMs: 100),
      sensorFailureRate: sensorFail,
      empty: empty,
      tickOverride: const Duration(milliseconds: 500),
    );

Future<void> _leave(WidgetTester tester) async {
  // Вихід з екрана: dispose() має зупинити таймери та закрити потоки.
  await tester.pumpWidget(const SizedBox());
}

void main() {
  testWidgets('завантаження -> дані', (WidgetTester tester) async {
    await tester.pumpWidget(GreenhouseApp(service: _svc()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Підсумок за добу'), findsOneWidget);
    expect(find.text('Температура'), findsOneWidget);
    expect(find.text('Вологість'), findsOneWidget);
    expect(find.text('Освітленість'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('Очікування показань'), findsNothing);
    await _leave(tester);
  });

  testWidgets('помилка з кнопкою Повторити', (WidgetTester tester) async {
    await tester.pumpWidget(GreenhouseApp(service: _svc(fail: 1)));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Повторити'), findsOneWidget);
    await tester.tap(find.text('Повторити'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Повторити'), findsOneWidget);
    await _leave(tester);
  });

  testWidgets('порожній список датчиків', (WidgetTester tester) async {
    await tester.pumpWidget(GreenhouseApp(service: _svc(empty: true)));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Датчиків ще не додано'), findsOneWidget);
    await _leave(tester);
  });

  testWidgets('збій датчика показується на картці, пауза працює',
      (WidgetTester tester) async {
    await tester.pumpWidget(GreenhouseApp(service: _svc(sensorFail: 1)));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('Збій датчика'), findsWidgets);
    expect(find.text('Пауза'), findsOneWidget);
    await tester.tap(find.text('Пауза'));
    await tester.pump();
    expect(find.text('Продовжити'), findsOneWidget);
    await _leave(tester);
  });
}
