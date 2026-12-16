import 'package:flutter_test/flutter_test.dart';
import 'package:lab03_counter_history/counter_controller.dart';

void main() {
  late CounterController controller;

  setUp(() {
    controller = CounterController(clock: () => DateTime(2026, 12, 16, 12));
  });

  test('increment збільшує значення й додає запис', () {
    controller.increment();
    expect(controller.value, 1);
    expect(controller.history.single.action, '+1');
  });

  test('decrement не опускає значення нижче нуля', () {
    expect(controller.decrement(), isFalse);
    expect(controller.value, 0);
    expect(controller.history, isEmpty);
  });

  test('decrement зменшує додатне значення', () {
    controller.increment();
    expect(controller.decrement(), isTrue);
    expect(controller.value, 0);
  });

  test('історія зберігає лише 10 останніх дій, найновіші першими', () {
    for (var i = 0; i < 12; i++) {
      controller.increment();
    }
    expect(controller.history.length, CounterController.maxHistory);
    expect(controller.history.first.value, 12);
    expect(controller.history.last.value, 3);
  });

  test('isHighlighted лише для кратних 10, крім нуля', () {
    expect(controller.isHighlighted, isFalse);
    for (var i = 0; i < 10; i++) {
      controller.increment();
    }
    expect(controller.isHighlighted, isTrue);
    controller.increment();
    expect(controller.isHighlighted, isFalse);
  });

  test('reset обнуляє значення й записується в історію', () {
    controller.increment();
    controller.reset();
    expect(controller.value, 0);
    expect(controller.history.first.action, 'Скидання');
  });
}
