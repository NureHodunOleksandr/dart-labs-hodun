import 'package:lab2/lab2.dart';

void main() {
  const line = 'Програмування Dart;Баличев М. Д.;лб;3;675;164';
  final a = Lesson.fromCsv(line);
  final b = Lesson.fromCsv(line);
  print('Розмір Set з двох однакових занять: ${{a, b}.length}');
  print(
    'cached повертає той самий об’єкт: '
    '${identical(Lesson.cached(line), Lesson.cached(line))}',
  );

  final repo = Repository<Event>()
    ..add(LessonEvent(a))
    ..add(const Consultation(3, 900, 'Баличев М. Д.'))
    ..add(const Exam(1, 540, 'Бази даних'));

  for (final event in repo.items) {
    print('${event.describe()} | пріоритет ${priority(event)}');
  }
  print('Події середи: ${repo.items.onDay(3).length}');

  final (:count, :firstDay) = repo.stats();
  print('Усього: $count, перший день: $firstDay');

  try {
    repo.add(const Exam(3, 675, 'Філософія'));
  } on StateError catch (e) {
    print(e.message);
  }
}
