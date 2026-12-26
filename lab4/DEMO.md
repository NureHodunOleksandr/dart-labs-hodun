# Сценарій відеодемонстрації на 3–5 хвилин

Відео має особисто записати автор Годун Олександр Васильович.

## Таймінг

- 0:00–0:25 — представлення автора, групи ПЗПІ-23-10, варіанта 4.
- 0:25–1:00 — показ структури пакета та ролей `lesson`, `storage`, `client`, `server`, `cli`.
- 1:00–1:45 — запуск `dart run bin/lab4.dart serve`, пояснення `shelf_router` і HTTP-коду відповіді.
- 1:45–2:30 — перевірка `/items`, фільтра `day=4`, некоректного `day`, пошуку id і POST.
- 2:30–3:15 — запуск `fetch` і `process`, пояснення потоку `openRead`/`utf8.decoder`/`LineSplitter`.
- 3:15–3:55 — показ серіалізованого запису, черги `_writeQueue` і ризику одночасного запису.
- 3:55–4:30 — запуск тестів і перекриття 12 сценаріїв.
- 4:30–5:00 — висновки й посилання на журнал аналізу та тестів.

## Команди

```powershell
cd lab4
dart pub get
dart run bin/lab4.dart serve --host=127.0.0.1 --port=8080 --file=data/db.json
```

У другому терміналі:

```powershell
Invoke-WebRequest http://127.0.0.1:8080/items
Invoke-WebRequest 'http://127.0.0.1:8080/items?day=4'
Invoke-WebRequest 'http://127.0.0.1:8080/items?day=x'
Invoke-WebRequest http://127.0.0.1:8080/items/2
Invoke-WebRequest http://127.0.0.1:8080/items/99
dart run bin/lab4.dart fetch --url=http://127.0.0.1:8080/items --day=4 --save=data/fetched.json
dart run bin/lab4.dart process --file=data/db.json --day=4
dart test --reporter expanded
```

## Пояснення коду

- `Lesson.fromJson` перевіряє типи pattern matching і кидає `FormatException`.
- `Storage.save` перезаписує JSON, а `_writeQueue` послідовно чергує записи.
- `fetchLessons` розрізняє `http.ClientException`, HTTP-статус і некоректне тіло.
- `buildHandler` реалізує GET/POST і коди 200, 400, 404, 409, 201.
