# Лабораторна робота 4: Модульний застосунок: файли, мережа та HTTP-сервіс

Варіант 4 — розклад занять групи.

## Запуск

```
dart pub get
dart run bin/lab4.dart fetch --url <адреса data/lessons.json>
dart run bin/lab4.dart serve --port 8080
dart run bin/lab4.dart process --file data/lessons.json
dart run bin/lab4.dart serve --port 8080
dart analyze
dart test --reporter expanded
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

### HTTP-сервіс і вебінтерфейс

Маршрути повертають JSON у UTF-8 з відповідним content-type. 404 означає, що заняття немає, 400 — некоректний запит, 409 — повторний id. logRequests журналює запити.

Після запуску команди `serve` вебінтерфейс доступний за адресою `http://localhost:8080/`. Статичні файли знаходяться у `web/index.html`, `web/css/style.css` та `web/js/app.js`. Інтерфейс завантажує реальні дані методом `GET /items`, створює записи методом `POST /items`, підтримує пошук, фільтри, сортування, таблицю й картки, світлу й темну теми. Додані заняття зберігаються у `data/db.json`.

### Маршрути вебінтерфейсу та API

- `/` — HTML-сторінка розкладу;
- `/css/style.css` — стилі інтерфейсу;
- `/js/app.js` — клієнська логіка;
- `GET /items` — усі заняття;
- `GET /items?day=4` — фільтрація за днем;
- `GET /items/<id>` — пошук одного заняття;
- `POST /items` — створення заняття.

## Залежності

- args — команди CLI; альтернатива: ручний розбір (більше коду та помилок).
- path — переносні шляхи; альтернатива: склеювання рядків.
- http — GET-запити та MockClient; альтернативи: dart:io HttpClient, dio.
- shelf, shelf_router — сервіс і маршрути; альтернативи: dart:io HttpServer, dart_frog.
- test — модульні тести (dev).
- lints — рекомендовані правила аналізатора (dev).

Оператор `!`, `late` у коді застосунку та `dynamic` не використовуються. `late` є лише в тестах: значення задаються в setUp.

Набір тестів містить перевірки моделі, CLI, Storage, MockClient, маршрутиків і статичних `/`/CSS/JS ресурсів. Поточний фактичний результат: 13 тестів пройдено, 0 провалено.
