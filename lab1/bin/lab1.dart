import 'package:lab1/lab1.dart';

void main() {
  final count = makeCounter();
  final results = rawLines.map((line) {
    count();
    return (line: line, result: parseLine(line));
  }).toList();

  for (final r in results.where((r) => r.result.error != null)) {
    print('ПОМИЛКА: ${r.result.error} | ${r.line}');
  }

  final lessons = results
      .map((r) => r.result.lesson)
      .nonNulls
      .where((l) => validate(l).isEmpty)
      .toList();
  print('Оброблено рядків: ${count() - 1}, коректних: ${lessons.length}\n');

  print(formatReport(sortLessons(lessons), maskNames: true));

  final labs = lessons.where(byType('лб')).map((l) => l.subject).toList();
  print('Лабораторні: ${labs.join(', ')}');

  final total = lessons.fold(0, (sum, l) => sum + l.minutes);
  if (lessons.isNotEmpty) {
    print('Середній час початку: ${formatTime(total ~/ lessons.length)}');
    final now = DateTime.now();
    final oldest = lessons
        .map((l) => ageInDays(l, now))
        .reduce((a, b) => a > b ? a : b);
    print('Найстаріший запис, днів: $oldest');
  }

  print('\nЗанять на тиждень за викладачами:');
  byTeacher(lessons).forEach((name, list) => print('$name: ${list.length}'));

  print('');
  print(
    formatReport(
      sortLessons(lessons, by: SortBy.subject, descending: true).take(3),
      title: 'Три останні дисципліни за абеткою',
    ),
  );
}
