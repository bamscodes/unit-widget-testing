import 'package:flutter_test/flutter_test.dart';
import 'package:unit_widget_testing/counter_controller.dart';

void main() {
  group('CounterController', () {
    late CounterController controller;

    setUp(() {
      controller = CounterController();
    });

    test('initial value should be 0', () {
      expect(controller.counter, 0);
    });

    test('increment should increase counter by 1', () {
      controller.increment();
      expect(controller.counter, 1);
      
      controller.increment();
      expect(controller.counter, 2);
    });

    test('decrement should decrease counter by 1', () {
      controller.increment();
      controller.increment();
      controller.decrement();
      expect(controller.counter, 1);
    });

    test('decrement should not go below 0', () {
      controller.decrement();
      expect(controller.counter, 0);
    });

    test('reset should set counter to 0', () {
      controller.increment();
      controller.increment();
      controller.reset();
      expect(controller.counter, 0);
    });
  });
}
