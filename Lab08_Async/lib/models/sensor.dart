/// Модель датчика теплиці.
class Sensor {
  const Sensor({
    required this.id,
    required this.name,
    required this.unit,
    required this.base,
    required this.amplitude,
    required this.intervalMs,
  });

  final String id;
  final String name;
  final String unit;

  /// Типове значення, навколо якого «коливаються» показання.
  final double base;

  /// Максимальне відхилення показання від типового значення.
  final double amplitude;

  /// Період оновлення показань, мс (за умовою 1000–2000).
  final int intervalMs;
}

/// Порогові значення показника.
class SensorThreshold {
  const SensorThreshold({required this.min, required this.max});

  final double min;
  final double max;

  bool isOutside(double value) => value < min || value > max;
}

/// Підсумок за добу.
class DailySummary {
  const DailySummary({
    required this.avgTemperature,
    required this.avgHumidity,
    required this.maxLight,
  });

  final double avgTemperature;
  final double avgHumidity;
  final double maxLight;
}

/// Дані, потрібні для першого показу екрана.
class Dashboard {
  const Dashboard({
    required this.sensors,
    required this.thresholds,
    required this.summary,
  });

  final List<Sensor> sensors;
  final Map<String, SensorThreshold> thresholds;
  final DailySummary summary;
}
