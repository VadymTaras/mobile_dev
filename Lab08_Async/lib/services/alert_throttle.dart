/// Обмежує частоту сповіщень: не частіше ніж раз на [minGap] для одного ключа.
class AlertThrottle {
  AlertThrottle({this.minGap = const Duration(seconds: 10), DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final Duration minGap;
  final DateTime Function() _clock;
  final Map<String, DateTime> _last = <String, DateTime>{};

  /// Повертає true, якщо сповіщення для [key] можна показати зараз.
  bool tryAcquire(String key) {
    final DateTime now = _clock();
    final DateTime? last = _last[key];
    if (last != null && now.difference(last) < minGap) return false;
    _last[key] = now;
    return true;
  }
}
