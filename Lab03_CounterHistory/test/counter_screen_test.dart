import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab03_counter_history/main.dart';

void main() {
  testWidgets('кнопка + збільшує лічильник і додає рядок в історію',
      (tester) async {
    await tester.pumpWidget(const CounterApp());
    expect(find.text('Дій ще не було'), findsOneWidget);

    await tester.tap(find.text('+'));
    await tester.pump();

    expect(find.text('1'), findsWidgets);
    expect(find.byType(ListTile), findsOneWidget);
  });

  testWidgets('кнопка − при нулі показує повідомлення', (tester) async {
    await tester.pumpWidget(const CounterApp());

    await tester.tap(find.text('−'));
    await tester.pump();

    expect(find.text('Значення не може бути від\'ємним'), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
  });
}
