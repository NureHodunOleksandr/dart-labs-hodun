# dart-labs-hodun

[Публічний репозиторій](https://github.com/NureHodunOleksandr/dart-labs-hodun)

Лабораторні роботи з дисципліни «Програмування мовою Dart», 2026 рік.

- Автор: Годун Олександр Васильович
- Група: ПЗПІ-23-10
- Університет: ХНУРЕ, кафедра програмної інженерії
- Варіант: 4 — розклад занять групи
- Останній день прийому за наданими умовами: 26.12.2026

## Роботи

| ЛР | Пакет | Опис |
|---|---|---|
| 1 | [Лабораторна 1](https://github.com/NureHodunOleksandr/dart-labs-hodun/tree/main/lab1) | Функції, колекції, рядки й дати |
| 2 | [Лабораторна 2](https://github.com/NureHodunOleksandr/dart-labs-hodun/tree/main/lab2) | Об'єктна модель предметної області |
| 3 | [Лабораторна 3](https://github.com/NureHodunOleksandr/dart-labs-hodun/tree/main/lab3) | Асинхронність, потоки й ізоляти |
| 4 | [Лабораторна 4](https://github.com/NureHodunOleksandr/dart-labs-hodun/tree/main/lab4) | CLI, JSON, файли, HTTP та shelf |

## Запуск із чистого клону

```powershell
git clone <URL-РЕПОЗИТОРІЮ>
cd dart-labs-hodun

foreach ($lab in 'lab1','lab2','lab3','lab4') {
  Push-Location $lab
  dart pub get
  dart format .
  dart analyze
  Pop-Location
}

dart run lab1/bin/lab1.dart
dart run lab2/bin/lab2.dart
dart run lab3/bin/lab3.dart
dart test lab1/test lab2/test lab3/test lab4/test --reporter expanded
cd lab4
dart run bin/lab4.dart help
```

## Фактичні перевірки

Перевірено Dart SDK 3.13.4 stable на Windows. Версію 3.14.5 із опису ЛР 2 у середовищі встановити не вдалося; фактичні перевірки виконані на 3.13.4.

| ЛР | Форматування | Аналіз | Компіляція | Тести |
|---|---|---|---|---|
| 1 | виконано | 0 issues | успішно: `C:\Temp\lab1-origin.exe` | 3/3 |
| 2 | виконано | 0 issues | успішно: `C:\Temp\lab2-origin.exe` | 3/3 |
| 3 | виконано | 0 issues | успішно: `C:\Temp\lab3-origin.exe` | 6/6 |
| 4 | виконано | 0 issues | успішно: `C:\Temp\lab4-final.exe` | 20/20 |

Журнали перевірок збережено в `analyze.txt` кожного пакета та у `test.txt` ЛР 1–4.
Для ЛР 4 фактичний набір містить 20 тестів, зокрема для статичного інтерфейсу, граничної валідації JSON та конкурентних POST.

## GitHub і доступ

Репозиторій вже опубліковано публічно на GitHub під обліковим записом `NureHodunOleksandr`. Для локальної роботи remote налаштовано на HTTPS.

Команда повторного налаштування публічного репозиторію:

```powershell
gh auth login
gh repo create dart-labs-hodun --private --source=. --remote=origin --push
```

Для відкриття доступу викладачу: GitHub, `Settings` → `Collaborators and teams` → додати викладача з правом `Read` або вище.

Матеріали до захисту: [DEFENSE.md](DEFENSE.md).

Звіт повної перевірки та синхронізації: [SYNC_REPORT.md](SYNC_REPORT.md).

## Невиконані особисті вимоги

- Відео 3–5 хвилин має особисто записати автор.
- Мінімум п’ять комітів у різні дні неможливо задовільнити зміною дат попередніх комітів.
- Стан GitHub Actions перевіряється окремою перевіркою після кожного push.
