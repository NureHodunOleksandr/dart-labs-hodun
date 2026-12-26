import 'package:lab2/lab2.dart';

void main() {
  final first = Lesson.cached('Бази даних;Петренко Н. В.;лб;4;790;272');
  final second = Lesson.cached('Бази даних;Петренко Н. В.;лб;4;790;272');
  print('Кеш: однаковий екземпляр — ${identical(first, second)}');

  final set = <Lesson>{first, second};
  print('Set розміру ${set.length} завдяки узгодженим == і hashCode');

  final lessons = <Lesson>[
    first,
    Lesson.cached('Програмування Dart;Іваненко О. П.;лк;1;465;287'),
  ];
  final repository = Repository<Lesson>()
    ..add(lessons[0])
    ..add(lessons[1]);
  print('items незмінне: ${repository.items.length} елементів');
  try {
    repository.items.clear();
  } on UnsupportedError catch (error) {
    print('Очікувана відмова зміни items: ${error.message}');
  }

  final events = <Event>[
    LessonEvent(lesson: first),
    Consultation(teacher: 'Іваненко О. П.', day: 4, start: 870),
    Exam(subject: 'Бази даних', day: 4, start: 600),
  ];
  print('Події четвертого дня:');
  for (final event in events.onDay(4)) {
    print('${priority(event)} — ${event.describe()}');
  }

  final (:count, :firstDay, :lastDay) = repository.stats();
  print('Статистика: count=$count, firstDay=$firstDay, lastDay=$lastDay');

  try {
    repository.add(
      const Lesson(
        subject: 'Конфлікт',
        teacher: 'Тестовий викладач',
        type: LessonType.lab,
        day: 4,
        start: 790,
        room: '1',
      ),
    );
  } on StateError catch (error) {
    print('Накладка: ${error.message}');
  }
}
