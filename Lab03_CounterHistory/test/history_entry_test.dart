import 'package:flutter_test/flutter_test.dart';
import 'package:lab03_counter_history/models/history_entry.dart';

void main() {
  test('timeLabel доповнює години, хвилини й секунди нулями', () {
    final entry = HistoryEntry(
      action: '+1',
      value: 1,
      time: DateTime(2026, 12, 16, 9, 5, 7),
    );
    expect(entry.timeLabel, '09:05:07');
  });
}
