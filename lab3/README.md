# Лабораторна 3. Асинхронна та паралельна обробка

Варіант 4 — розклад занять групи. Автор: Годун Олександр Васильонович, ПЗПІ-23-10, ХНУРЕ.

## Структура

- `lib/lab3.dart` містить `Lesson`, `LessonStore`, broadcast-події та `async*` потоки.
- `bin/lab3.dart` демонструє послідовне й одночасне очікування, помилки, ізоляти та потік даних.
- `test/lab3_test.dart` містить шість змістовних асинхронних тестів.

Затримку можна задати через `LessonStore(delay: ...)`. Кожна підписка broadcast-потоку скасовується явно. Поток `watchAll` лініво читає копію поточного стану сховища.

## Запуск і перевірка

```powershell
cd lab3
dart pub get
dart run bin/lab3.dart
dart test --reporter expanded
dart analyze
dart compile exe bin/lab3.dart -o C:\Temp\lab3.exe
```

Прямі runtime-залежності: SDK (`dart:async`, `dart:isolate`). Залежність розробки: `test`. Правила `unawaited_futures` і `discarded_futures` увімкнено в `analysis_options.yaml`.

Журнали: [results/analyze.txt](results/analyze.txt), [results/test.txt](results/test.txt).
