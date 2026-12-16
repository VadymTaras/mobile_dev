# Практична робота №3: Hello World у Flutter (варіант 3 — лічильник із історією)

**Дисципліна:** Програмування для мобільних платформ  
**Виконавець:** студент групи аІк43 Тарас Вадим

## Що зроблено

Застосунок з одного екрана: лічильник із кнопками «+», «−», «Скинути» та списком десяти останніх дій із часом.

- Значення не може бути від'ємним: при спробі зменшити 0 з'являється повідомлення (`SnackBar`), а в історію запис не потрапляє.
- Коли значення кратне 10 (і не дорівнює 0), число лічильника змінює колір на `colorScheme.tertiary`.
- Історія будується через `ListView.builder`, найновіші дії зверху; зберігається не більше 10 записів.
- Колір беремо з `Theme.of(context)`, а не задаємо жорстко.

## Структура коду

```
lib/
  main.dart                  кореневий віджет CounterApp, тема
  counter_screen.dart        екран: кнопки, число, список історії
  counter_controller.dart    CounterController (ChangeNotifier): значення, правила, історія
  models/history_entry.dart  модель одного запису історії
test/
  history_entry_test.dart
  counter_controller_test.dart
  counter_screen_test.dart
```

Логіка винесена з віджетів у `CounterController`, тому правила (не нижче нуля, ліміт у 10 записів, кратність 10) перевіряються звичайними unit-тестами без інтерфейсу. Екран підписується на контролер через `ListenableBuilder`; `CounterController` створюється у `State` екрана й звільняється в `dispose()`.

## Запуск

Потрібен Flutter SDK з Dart 3.14 або новішим (перевірено на Flutter 3.50.2, Dart 3.14.2).

```bash
cd Lab03_CounterHistory
flutter pub get
flutter run -d chrome
```

Перевірка якості:

```bash
flutter analyze   # No issues found!
flutter test      # 9 тестів
```

## Скриншоти

Застосунок зібрано як Flutter web і знято в Chrome (збірка `flutter build web`, розмір вікна 420×800). Знімки екрана зроблено з реального запуску.

| Початковий стан | Значення 10 та історія | Спроба зменшити 0 |
|---|---|---|
| ![початковий стан](docs/app-initial.png) | ![10 і історія](docs/app-history-highlight.png) | ![повідомлення](docs/app-negative-warning.png) |

Повний вивід `flutter doctor -v`: [docs/flutter-doctor.txt](docs/flutter-doctor.txt). Для цільової платформи (Chrome, web) усі пункти зелені. Червоні позначки стосуються лише Android toolchain і Visual Studio: Android SDK та Windows-збірка на цьому комп'ютері не встановлені й у роботі не використовувались. Спотворений текст у рядку «Windows Version» — особливість `flutter doctor` на російськомовній Windows. Запуску на реальному пристрої не було.

## Труднощі та розв'язання

- **Застарілий імпорт.** `package:flutter/material.dart` у Flutter 3.50 позначений як deprecated, через що `flutter analyze` видавав попередження. Додано залежність `material_ui`, і імпорти змінено на `package:material_ui/material_ui.dart`; після цього аналізатор чистий.
- **Від'ємні значення.** Перевірка винесена в `decrement()`, який повертає `false` замість зміни стану. Екран за цим результатом вирішує, чи показувати повідомлення, а контролер нічого не знає про інтерфейс.
- **Час у тестах.** `CounterController` приймає функцію `clock`, тому в тестах час підставляється, а в застосунку береться `DateTime.now`.
