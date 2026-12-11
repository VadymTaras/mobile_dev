import 'dart:math';

/// Імітація мережі: затримка та керована частота збоїв.
class FakeApi {
  FakeApi({this.failureRate = 0.2, this.delayMs = 800, Random? random})
      : _random = random ?? Random();

  /// Імовірність збою запиту (0.0 - ніколи, 1.0 - завжди).
  final double failureRate;

  /// Затримка відповіді за замовчуванням, мс.
  final int delayMs;
  final Random _random;

  Future<T> request<T>(T Function() respond, {int? delayMs}) async {
    await Future<void>.delayed(Duration(milliseconds: delayMs ?? this.delayMs));
    if (_random.nextDouble() < failureRate) {
      throw StateError('Сервер недоступний');
    }
    return respond();
  }
}
