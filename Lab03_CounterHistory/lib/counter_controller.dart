import 'package:flutter/foundation.dart';

import 'models/history_entry.dart';

/// Стан лічильника та історія останніх дій.
class CounterController extends ChangeNotifier {
  CounterController({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const int maxHistory = 10;

  final DateTime Function() _clock;
  final List<HistoryEntry> _history = [];
  int _value = 0;

  int get value => _value;

  /// Останні дії, найновіші першими.
  List<HistoryEntry> get history => List.unmodifiable(_history);

  /// Кратне 10 й не нульове значення виділяється кольором.
  bool get isHighlighted => _value != 0 && _value % 10 == 0;

  void increment() {
    _value++;
    _record('+1');
  }

  /// Повертає false, якщо значення вже 0 і зменшення заборонене.
  bool decrement() {
    if (_value == 0) return false;
    _value--;
    _record('−1');
    return true;
  }

  void reset() {
    _value = 0;
    _record('Скидання');
  }

  void _record(String action) {
    _history.insert(
      0,
      HistoryEntry(action: action, value: _value, time: _clock()),
    );
    if (_history.length > maxHistory) {
      _history.removeLast();
    }
    notifyListeners();
  }
}
