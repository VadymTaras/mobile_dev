import 'dart:async';
import 'dart:math';

import '../models/sensor.dart';

/// Джерело показань одного датчика на базі [StreamController].
///
/// Пауза зупиняє таймер (джерело подій), а не лише приховує показання в UI.
/// Збій датчика передається через `addError` і не закриває потік.
class SensorFeed {
  SensorFeed(
    this.sensor, {
    this.failureRate = 0.0,
    Duration? interval,
    Random? random,
  })  : interval = interval ?? Duration(milliseconds: sensor.intervalMs),
        _random = random ?? Random();

  final Sensor sensor;
  final double failureRate;
  final Duration interval;
  final Random _random;

  // broadcast: на потік підписані і картка (StreamBuilder), і слухач порогів.
  final StreamController<double> _controller = StreamController<double>.broadcast();
  Timer? _timer;

  Stream<double> get stream => _controller.stream;
  bool get isRunning => _timer?.isActive ?? false;
  bool get isClosed => _controller.isClosed;

  void start() {
    if (_controller.isClosed || isRunning) return;
    _timer = Timer.periodic(interval, (_) => _tick());
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
  }

  void resume() => start();

  void _tick() {
    if (_random.nextDouble() < failureRate) {
      _controller.addError(StateError('Датчик "${sensor.name}" не відповідає'));
      return;
    }
    final double offset = (_random.nextDouble() * 2 - 1) * sensor.amplitude;
    _controller.add(double.parse((sensor.base + offset).toStringAsFixed(1)));
  }

  Future<void> dispose() async {
    pause();
    await _controller.close();
  }
}
