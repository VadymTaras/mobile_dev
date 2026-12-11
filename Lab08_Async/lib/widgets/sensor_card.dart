import 'package:material_ui/material_ui.dart';

import '../models/sensor.dart';
import '../services/sensor_feed.dart';

/// Картка датчика: власний StreamBuilder, збій одного датчика не чіпає інші.
class SensorCard extends StatelessWidget {
  const SensorCard({super.key, required this.feed, required this.threshold});

  final SensorFeed feed;
  final SensorThreshold threshold;

  @override
  Widget build(BuildContext context) {
    final Sensor sensor = feed.sensor;
    return StreamBuilder<double>(
      stream: feed.stream,
      builder: (BuildContext context, AsyncSnapshot<double> snap) {
        Color color = Colors.green;
        Widget body;
        if (snap.hasError) {
          color = Colors.grey;
          body = Text('Збій датчика: ${snap.error}',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface));
        } else if (!snap.hasData) {
          body = const Text('Очікування показань…');
        } else {
          final double v = snap.data!;
          final bool out = threshold.isOutside(v);
          if (out) color = Colors.deepOrange;
          // FittedBox зменшує довгий рядок, щоб він не обрізався в картці
          body = FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              '$v ${sensor.unit}${out ? '  (поза порогом)' : ''}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: out ? Colors.deepOrange : null,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          );
        }
        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: color, width: 2),
          ),
          color: color.withValues(alpha: 0.08),
          child: ListTile(
            title: Text(sensor.name),
            subtitle: Text(
                'Поріг: ${threshold.min}–${threshold.max} ${sensor.unit}; '
                'оновлення ${sensor.intervalMs / 1000} с'),
            trailing: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 170),
              child: body,
            ),
          ),
        );
      },
    );
  }
}
