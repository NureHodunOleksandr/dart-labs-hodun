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
dart test lab3/test lab4/test --reporter expanded
cd lab4
dart run bin/lab4.dart help
```

## Фактичні перевірки

Перевірено Dart SDK 3.13.4 stable на Windows. Версію 3.14.5 із опису ЛР 2 у середовищі встановити не вдалося; фактичні перевірки виконані на 3.13.4.

| ЛР | Форматування | Аналіз | Компіляція | Тести |
|---|---|---|---|---|
| 1 | виконано | 0 issues | успішно: `C:\Temp\lab1.exe` | немає тестового набору |
| 2 | виконано | 0 issues | успішно: `C:\Temp\lab2.exe` | немає тестового набору |
| 3 | виконано | 0 issues | успішно: `C:\Temp\lab3.exe` | 6/6 |
| 4 | виконано | 0 issues | успішно: `C:\Temp\lab4.exe` | 12/12 |

Для ЛР 1–2 додано демонстраційні `dart run`. Для ЛР 3–4 журнали analyzer/test будуть збережені в папках `results` після остаточного проходу.

## GitHub і доступ

До підтвердження автентифікації GitHub CLI репозиторій не публікується. Фактично перевірено `gh version 2.108.0`; `gh auth status` показує, що обліковий запис не залогінений.

Приватний репозиторій створюють командою:

```powershell
gh auth login
gh repo create dart-labs-hodun --private --source=. --remote=origin --push
```

Для відкриття доступу викладачу: GitHub, `Settings` → `Collaborators and teams` → додати викладача з правом `Read` або вище.

Матеріали до захисту: [DEFENSE.md](DEFENSE.md).

## Невиконані особисті вимоги

- Публікація і клікабельні посилання поки не підтверджені без GitHub CLI/автентифікації.
- Відео 3–5 хвилин має особисто записати автор.
- Мінімум п’ять комітів у різні дні неможливо чесно задовільнити зміною дат; коміти не створюються з фальсифікованими датами.
