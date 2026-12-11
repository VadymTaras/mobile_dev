import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pr8_greenhouse/models/sensor.dart';
import 'package:pr8_greenhouse/services/alert_throttle.dart';
import 'package:pr8_greenhouse/services/fake_api.dart';
import 'package:pr8_greenhouse/services/greenhouse_service.dart';
import 'package:pr8_greenhouse/services/sensor_feed.dart';

const Sensor _s = Sensor(
    id: 't', name: 'Температура', unit: '°C', base: 24, amplitude: 6, intervalMs: 10);

void main() {
  group('FakeApi', () {
    test('failureRate 0 повертає результат', () async {
      final FakeApi api = FakeApi(failureRate: 0, delayMs: 1);
      expect(await api.request(() => 42), 42);
    });
    test('failureRate 1 кидає StateError', () async {
      final FakeApi api = FakeApi(failureRate: 1, delayMs: 1);
      expect(api.request(() => 42), throwsStateError);
    });
  });

  group('GreenhouseService.loadDashboard', () {
    test('паралельне завантаження швидше за послідовне', () async {
      final GreenhouseService svc =
          GreenhouseService(api: FakeApi(failureRate: 0, delayMs: 100));
      final Stopwatch sw = Stopwatch()..start();
      final Dashboard d = await svc.loadDashboard();
      sw.stop();
      expect(d.sensors.length, 3);
      // Послідовно було б 100 + 400 + 700 = 1200 мс (затримки 100/400/700).
      expect(sw.elapsedMilliseconds, lessThan(1000));
    });
    test('тайм-аут дає GreenhouseException', () async {
      final GreenhouseService svc = GreenhouseService(
        api: FakeApi(failureRate: 0, delayMs: 200),
        loadTimeout: const Duration(milliseconds: 20),
      );
      expect(svc.loadDashboard(), throwsA(isA<GreenhouseException>()));
    });
    test('збій запиту дає GreenhouseException', () async {
      final GreenhouseService svc =
          GreenhouseService(api: FakeApi(failureRate: 1, delayMs: 1));
      expect(svc.loadDashboard(), throwsA(isA<GreenhouseException>()));
    });
    test('сценарій empty повертає порожній список', () async {
      final GreenhouseService svc =
          GreenhouseService(api: FakeApi(failureRate: 0, delayMs: 1), empty: true);
      expect((await svc.loadDashboard()).sensors, isEmpty);
    });
  });

  group('SensorFeed', () {
    test('видає значення в межах base±amplitude', () async {
      final SensorFeed f = SensorFeed(_s, random: Random(1));
      final List<double> got = <double>[];
      final StreamSubscription<double> sub = f.stream.listen(got.add);
      f.start();
      await Future<void>.delayed(const Duration(milliseconds: 80));
      await sub.cancel();
      await f.dispose();
      expect(got, isNotEmpty);
      expect(got.every((double v) => v >= 18 && v <= 30), isTrue);
    });
    test('пауза зупиняє таймер, resume відновлює', () async {
      final SensorFeed f = SensorFeed(_s, random: Random(2));
      int count = 0;
      final StreamSubscription<double> sub = f.stream.listen((_) => count++);
      f.start();
      await Future<void>.delayed(const Duration(milliseconds: 60));
      f.pause();
      expect(f.isRunning, isFalse);
      final int atPause = count;
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(count, atPause);
      f.resume();
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(count, greaterThan(atPause));
      await sub.cancel();
      await f.dispose();
    });
    test('збій іде через addError і потік не закривається', () async {
      final SensorFeed f = SensorFeed(_s, failureRate: 1, random: Random(3));
      int errors = 0;
      final StreamSubscription<double> sub =
          f.stream.listen((_) {}, onError: (Object _) => errors++);
      f.start();
      await Future<void>.delayed(const Duration(milliseconds: 80));
      expect(errors, greaterThan(1));
      expect(f.isClosed, isFalse);
      await sub.cancel();
      await f.dispose();
      expect(f.isClosed, isTrue);
      expect(f.isRunning, isFalse);
    });
  });

  group('AlertThrottle', () {
    test('не частіше ніж раз на 10 с для одного датчика', () {
      DateTime now = DateTime(2026, 1, 1, 12);
      final AlertThrottle t = AlertThrottle(clock: () => now);
      expect(t.tryAcquire('temp'), isTrue);
      now = now.add(const Duration(seconds: 5));
      expect(t.tryAcquire('temp'), isFalse);
      expect(t.tryAcquire('hum'), isTrue); // інший датчик незалежний
      now = now.add(const Duration(seconds: 6));
      expect(t.tryAcquire('temp'), isTrue);
    });
  });
}
