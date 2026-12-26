# Лабораторна робота 4: Модульний застосунок: файли, мережа та HTTP-сервіс

Варіант 4 — розклад занять групи.

## Запуск

```
dart pub get
dart run bin/lab4.dart fetch --url <адреса data/lessons.json>
dart run bin/lab4.dart serve --port 8080
dart run bin/lab4.dart process --file data/lessons.json
dart analyze
dart test
```

## Рішення

### Структура та залежності

Логіка міститься в lib/src/, фасад lib/lab4.dart експортує її, а bin/lab4.dart лише викликає run. args розбирає команди, path будує шляхи, http виконує запити, shelf і shelf_router реалізують сервіс. test і lints потрібні тільки під час розробки, тому належать до dev_dependencies.

### Ручна серіалізація JSON

fromJson перевіряє типи зразком; некоректні дані дають FormatException.

### Файли

Дані зберігаються у data/db.json. Великий файл читається потоково через openRead, utf8.decoder і LineSplitter.

### Мережа та три рівні відмов

Відсутність з’єднання дає ClientException (код 69), неуспішний статус — HttpStatusException (76), некоректне тіло — FormatException (65). Обмеження часу дає TimeoutException (75). Помилки виводяться у stderr. Клієнт передається параметром, тому в тестах його замінює MockClient.

### HTTP-сервіс

Маршрути повертають JSON у UTF-8 з відповідним content-type. 404 означає, що заняття немає, 400 — некоректний запит, 409 — повторний id. logRequests журналює запити.

## Залежності

- args — команди CLI; альтернатива: ручний розбір (більше коду та помилок).
- path — переносні шляхи; альтернатива: склеювання рядків.
- http — GET-запити та MockClient; альтернативи: dart:io HttpClient, dio.
- shelf, shelf_router — сервіс і маршрути; альтернативи: dart:io HttpServer, dart_frog.
- test — модульні тести (dev).
- lints — рекомендовані правила аналізатора (dev).

Оператор `!`, `late` у коді застосунку та `dynamic` не використовуються. `late` є лише в тестах: значення задаються в setUp.
