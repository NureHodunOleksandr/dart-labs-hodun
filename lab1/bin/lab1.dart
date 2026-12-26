import 'package:lab1/lab1.dart';

void main() {
  const input = <String>[
    'Програмування Dart;Іваненко О. П.;лк;1;07:45;287;2026-09-01',
    'Бази даних;Петренко Н. В.;лб;4;13:10;272;2026-09-02',
    'Алгоритми;Сидоренко А. І.;пз;2;09:30;310;2026-09-03',
    'Дискретна математика;Коваль М. С.;лк;3;10:20;215;2026-09-04',
    'Фізика;Бондар О. В.;пз;5;08:15;118;2026-09-05',
    'Іноземна мова;Мельник Л. К.;пз;6;11:00;204;2026-09-06',
    'Програмна інженерія;Іваненко О. П.;лк;1;14:30;287;2026-09-07',
    'Операційні системи;Петренко Н. В.;лб;2;12:40;301;2026-09-08',
    'Компʼютерні мережі;Сидоренко А. І.;лб;4;15:20;272;2026-09-09',
    'Web-технології;Коваль М. С.;пз;3;09:00;225;2026-09-10',
    'Бази даних;Бондар О. В.;лк;5;13:50;118;2026-09-11',
    'Алгоритми;Мельник Л. К.;лб;6;16:10;204;2026-09-12',
    'Невідомий предмет;Коваль М. С.;сем;2;09:00;225;2026-09-13',
    'Фізика;Бондар О. В.;пз;7;08:15;118;2026-09-14',
    'Дискретна математика;Петренко Н. В.;лк;3;24:10;215;2026-09-15',
    'Лише три поля;викладач;лк',
  ];

  final parsed = input.map(parseLine).toList();
  final lessons = parsed
      .where((result) => result.lesson != null)
      .map((result) => result.lesson!)
      .toList();

  print('Розбір 16 рядків: ${lessons.length} коректних');
  var rejected = 0;
  for (final result in parsed) {
    if (result.error != null) {
      rejected++;
      print('Відхилено $rejected: ${result.error}');
    }
  }

  print(report(lessons));
  print('Групування за викладачем:');
  for (final entry in byTeacher(lessons).entries) {
    print('${entry.key}: ${entry.value.length}');
  }

  print('Сортування за предметом:');
  for (final lesson in sortLessons(lessons, by: SortBy.subject)) {
    print('${lesson.subject} — ${lesson.teacher}');
  }

  final labs = lessons.where(byType('лб')).toList();
  print('Лабораторні: ${labs.length}');
  final counter = makeCounter();
  print('Лічильник: ${counter()}, ${counter()}, ${counter()}');
  print(
    'Маскування: ${maskTeacher('Іваненко О. П.')}, '
    '${maskTeacher('Петренко Н. В.')}',
  );

  if (lessons.isNotEmpty) {
    print(
      'Вік першого запису: ${ageInDays(lessons.first, DateTime(2026, 12, 26))} днів',
    );
  }
  print(report(<Lesson>[]));
}
