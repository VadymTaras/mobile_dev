import 'dart:async';

import '../models/sensor.dart';
import 'fake_api.dart';
import 'sensor_feed.dart';

/// Помилка завантаження початкових даних (зрозуміла користувачу).
class GreenhouseException implements Exception {
  GreenhouseException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Сервіс теплиці: імітація запитів до сервера і створення потоків показань.
class GreenhouseService {
  GreenhouseService({
    FakeApi? api,
    this.sensorFailureRate = 0.0,
    this.empty = false,
    this.loadTimeout = const Duration(seconds: 3),
    this.tickOverride,
  }) : api = api ?? FakeApi();

  final FakeApi api;

  /// Імовірність збою одного показання датчика (потік не закривається).
  final double sensorFailureRate;

  /// Сценарій «порожньо»: сервер повертає порожній список датчиків.
  final bool empty;
  final Duration loadTimeout;

  /// Для тестів: замінює період оновлення датчиків.
  final Duration? tickOverride;

  static const List<Sensor> _sensors = <Sensor>[
    Sensor(id: 'temp', name: 'Температура', unit: '°C', base: 24, amplitude: 6, intervalMs: 1000),
    Sensor(id: 'hum', name: 'Вологість', unit: '%', base: 60, amplitude: 25, intervalMs: 1500),
    Sensor(id: 'light', name: 'Освітленість', unit: 'лк', base: 800, amplitude: 500, intervalMs: 2000),
  ];

  static const Map<String, SensorThreshold> _thresholds = <String, SensorThreshold>{
    'temp': SensorThreshold(min: 18, max: 28),
    'hum': SensorThreshold(min: 40, max: 80),
    'light': SensorThreshold(min: 400, max: 1100),
  };

  Future<List<Sensor>> loadSensors() =>
      api.request(() => empty ? <Sensor>[] : _sensors, delayMs: api.delayMs);

  Future<Map<String, SensorThreshold>> loadThresholds() =>
      api.request(() => _thresholds, delayMs: api.delayMs + 300);

  Future<DailySummary> loadSummary() => api.request(
        () => const DailySummary(avgTemperature: 23.4, avgHumidity: 62, maxLight: 1240),
        delayMs: api.delayMs + 600,
      );

  /// Три запити виконуються паралельно ((f1, f2, f3).wait) з тайм-аутом.
  Future<Dashboard> loadDashboard() async {
    try {
      final (List<Sensor> sensors, Map<String, SensorThreshold> thresholds, DailySummary summary) =
          await (loadSensors(), loadThresholds(), loadSummary())
              .wait
              .timeout(loadTimeout);
      return Dashboard(sensors: sensors, thresholds: thresholds, summary: summary);
    } on TimeoutException {
      throw GreenhouseException(
        'Сервер не відповів за ${loadTimeout.inSeconds} с',
      );
    } on ParallelWaitError<(List<Sensor>?, Map<String, SensorThreshold>?, DailySummary?),
        (AsyncError?, AsyncError?, AsyncError?)> catch (e) {
      final AsyncError? first = e.errors.$1 ?? e.errors.$2 ?? e.errors.$3;
      throw GreenhouseException('Не вдалося завантажити дані: ${first?.error}');
    }
  }

  SensorFeed createFeed(Sensor sensor) => SensorFeed(
        sensor,
        failureRate: sensorFailureRate,
        interval: tickOverride,
      );
}
