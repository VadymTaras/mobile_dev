/// Один запис в історії дій лічильника.
class HistoryEntry {
  const HistoryEntry({
    required this.action,
    required this.value,
    required this.time,
  });

  /// Назва дії: «+1», «−1» або «Скидання».
  final String action;

  /// Значення лічильника після дії.
  final int value;

  /// Момент виконання дії.
  final DateTime time;

  /// Час у форматі ГГ:ХХ:СС.
  String get timeLabel {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(time.hour)}:${two(time.minute)}:${two(time.second)}';
  }
}
