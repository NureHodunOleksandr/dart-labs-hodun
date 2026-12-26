# Лабораторна 4. CLI, JSON, файли, HTTP та shelf

Варіант 4 — розклад занять групи. Автор: Годун Олександр Васильонович, ПЗПІ-23-10, ХНУРЕ.

## Структура

- `lib/lab4.dart` експортує публічний API.
- `lib/src/lesson.dart` — модель і ручне перетворення JSON.
- `lib/src/storage.dart` — JSON-файл і потокове читання через `openRead`, `utf8.decoder`, `LineSplitter`.
- `lib/src/client.dart` — HTTP-клієнт з розрізненням відмов.
- `lib/src/server.dart` — маршрути shelf.
- `lib/src/cli.dart` — команди `fetch`, `serve`, `process`.
- `bin/lab4.dart` викликає `run`.

Потоки: асинхронне читання з декодуванням UTF-8; синхронне перетворення JSON виконується після зібрання рядків, бо цілісний JSON-масив неможливо коректно розібрати частинами.

## Команди

```powershell
cd lab4
dart pub get
dart run bin/lab4.dart help
dart run bin/lab4.dart process --file=data/db.json --day=4
dart run bin/lab4.dart serve --host=127.0.0.1 --port=8080 --file=data/db.json
```

У другому терміналі:

```powershell
dart run bin/lab4.dart fetch --url=http://127.0.0.1:8080/items --day=4 --save=data/fetched.json
Invoke-WebRequest http://127.0.0.1:8080/items
Invoke-WebRequest http://127.0.0.1:8080/items/1
Invoke-WebRequest http://127.0.0.1:8080/items/99
Invoke-WebRequest 'http://127.0.0.1:8080/items?day=x'
```

## Маршрути

- `GET /items` і `GET /items?day=4` повертають 200.
- Нечисловий `day` повертає 400.
- `GET /items/<id>` повертає 200 або 404.
- `POST /items` повертає 201, 400 для некоректного тіла і 409 для повторного id.

## Залежності

`args`, `path`, `http`, `shelf` та `shelf_router` — прямі runtime-залежності; `test` і `lints` — для розробки. Одночасні записи усунено через чергу `_writeQueue` у `Storage`: операції запису виконуються послідовно, а читання чекає черги.

## Перевірка

```powershell
dart test --reporter expanded
dart analyze
dart format --output=none --set-exit-if-changed .
dart compile exe bin/lab4.dart -o C:\Temp\lab4.exe
```

Журнали: [results/analyze.txt](results/analyze.txt), [results/test.txt](results/test.txt). Сценарій відео: [DEMO.md](DEMO.md).
