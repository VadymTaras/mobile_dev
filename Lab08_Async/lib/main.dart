import 'package:material_ui/material_ui.dart';

import 'screens/greenhouse_screen.dart';
import 'services/fake_api.dart';
import 'services/greenhouse_service.dart';

// Параметри для демонстрації станів без зміни коду віджетів:
//   --dart-define=FAILURE_RATE=1.0   (помилка завантаження)
//   --dart-define=SENSOR_FAILURE=0.3 (збої окремих датчиків)
//   --dart-define=EMPTY=true         (порожній список датчиків)
//   --dart-define=DELAY_MS=20000     (повільна мережа)
final double _failureRate = double.parse(const String.fromEnvironment('FAILURE_RATE', defaultValue: '0.0'));
final double _sensorFailure = double.parse(const String.fromEnvironment('SENSOR_FAILURE', defaultValue: '0.15'));
const bool _empty = bool.fromEnvironment('EMPTY');
const int _delayMs = int.fromEnvironment('DELAY_MS', defaultValue: 800);

void main() {
  runApp(GreenhouseApp(
    service: GreenhouseService(
      api: FakeApi(failureRate: _failureRate, delayMs: _delayMs),
      sensorFailureRate: _sensorFailure,
      empty: _empty,
    ),
  ));
}

class GreenhouseApp extends StatelessWidget {
  const GreenhouseApp({super.key, required this.service});

  final GreenhouseService service;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Розумна теплиця',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      home: GreenhouseScreen(service: service),
    );
  }
}
