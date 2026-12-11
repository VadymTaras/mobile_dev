import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/sensor.dart';
import '../services/alert_throttle.dart';
import '../services/greenhouse_service.dart';
import '../services/sensor_feed.dart';
import '../widgets/sensor_card.dart';

class GreenhouseScreen extends StatefulWidget {
  const GreenhouseScreen({super.key, required this.service});

  final GreenhouseService service;

  @override
  State<GreenhouseScreen> createState() => _GreenhouseScreenState();
}

class _GreenhouseScreenState extends State<GreenhouseScreen> {
  // Future створюється в initState/обробнику, а не в build().
  late Future<Dashboard> _dashboard;
  final Map<String, SensorFeed> _feeds = <String, SensorFeed>{};
  final List<StreamSubscription<double>> _subs = <StreamSubscription<double>>[];
  final AlertThrottle _throttle = AlertThrottle();
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _dashboard = _load();
  }

  Future<Dashboard> _load() async {
    final Dashboard data = await widget.service.loadDashboard();
    // Після await віджет міг бути видалений зі стану.
    if (!mounted) return data;
    _stopFeeds();
    for (final Sensor s in data.sensors) {
      final SensorFeed feed = widget.service.createFeed(s);
      _feeds[s.id] = feed;
      final SensorThreshold t = data.thresholds[s.id]!;
      _subs.add(feed.stream.listen(
        (double v) => _onReading(s, t, v),
        onError: (Object _) {}, // збій показується на картці
      ));
      feed.start();
    }
    setState(() => _paused = false); // оновлює кнопку «Пауза» в AppBar
    return data;
  }

  void _onReading(Sensor s, SensorThreshold t, double v) {
    if (!mounted || !t.isOutside(v) || !_throttle.tryAcquire(s.id)) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${s.name}: $v ${s.unit} поза порогом ${t.min}–${t.max}'),
        duration: const Duration(seconds: 3),
      ));
  }

  void _retry() {
    setState(() {
      _dashboard = _load();
    });
  }

  void _togglePause() {
    setState(() {
      _paused = !_paused;
      for (final SensorFeed f in _feeds.values) {
        _paused ? f.pause() : f.resume();
      }
    });
  }

  void _stopFeeds() {
    for (final StreamSubscription<double> s in _subs) {
      s.cancel();
    }
    _subs.clear();
    for (final SensorFeed f in _feeds.values) {
      f.dispose();
    }
    _feeds.clear();
  }

  @override
  void dispose() {
    _stopFeeds(); // підписки, таймери і StreamController
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Розумна теплиця'),
        actions: <Widget>[
          TextButton.icon(
            onPressed: _feeds.isEmpty ? null : _togglePause,
            icon: Icon(_paused ? Icons.play_arrow : Icons.pause),
            label: Text(_paused ? 'Продовжити' : 'Пауза'),
          ),
        ],
      ),
      body: FutureBuilder<Dashboard>(
        future: _dashboard,
        builder: (BuildContext context, AsyncSnapshot<Dashboard> snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Завантаження датчиків, порогів і підсумку…'),
                ],
              ),
            );
          }
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 12),
                    Text('${snap.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(onPressed: _retry, child: const Text('Повторити')),
                  ],
                ),
              ),
            );
          }
          final Dashboard data = snap.data!;
          if (data.sensors.isEmpty) {
            return const Center(child: Text('Датчиків ще не додано'));
          }
          return ListView(
            padding: const EdgeInsets.all(12),
            children: <Widget>[
              Card(
                child: ListTile(
                  title: const Text('Підсумок за добу'),
                  subtitle: Text(
                    'Середня температура ${data.summary.avgTemperature} °C, '
                    'вологість ${data.summary.avgHumidity} %, '
                    'макс. освітленість ${data.summary.maxLight} лк',
                  ),
                ),
              ),
              for (final Sensor s in data.sensors)
                SensorCard(feed: _feeds[s.id]!, threshold: data.thresholds[s.id]!),
            ],
          );
        },
      ),
    );
  }
}
