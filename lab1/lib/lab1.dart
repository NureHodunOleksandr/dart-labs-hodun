typedef Lesson = ({
  String subject,
  String teacher,
  String type,
  int day,
  int minutes,
  String room,
  DateTime added,
});

typedef ParseResult = ({Lesson? lesson, String? error});

enum SortBy { schedule, subject }

const fieldCount = 7;
const lessonTypes = <String>{'лк', 'пз', 'лб'};
final _time = RegExp(r'^(?<hour>[0-2]?\d):(?<minute>[0-5]?\d)$');

ParseResult parseLine(String line) {
  ParseResult fail(String message) => (lesson: null, error: message);
  final fields = line.split(';').map((field) => field.trim()).toList();
  if (fields.length != fieldCount) {
    return fail('очікувалося $fieldCount полів, отримано ${fields.length}');
  }
  if (fields.any((field) => field.isEmpty)) return fail('порожнє поле');

  final [subject, teacher, type, dayText, timeText, room, dateText] = fields;
  if (!lessonTypes.contains(type)) return fail('невідомий тип "$type"');

  final day = int.tryParse(dayText);
  if (day == null) return fail('день не є числом: "$dayText"');

  final match = _time.firstMatch(timeText);
  if (match == null) return fail('некоректний формат часу: "$timeText"');
  final hour = int.tryParse(match.namedGroup('hour') ?? '') ?? -1;
  final minute = int.tryParse(match.namedGroup('minute') ?? '') ?? -1;
  if (hour > 23 || minute > 59) {
    return fail('неіснуючий час: "$timeText"');
  }

  final added = DateTime.tryParse(dateText);
  if (added == null) return fail('некоректна дата: "$dateText"');

  final lesson = (
    subject: subject,
    teacher: teacher,
    type: type,
    day: day,
    minutes: hour * 60 + minute,
    room: room,
    added: added,
  );
  final validationError = validate(lesson);
  if (validationError != null) return fail(validationError);

  return (lesson: lesson, error: null);
}

String? validate(Lesson lesson) {
  if (lesson.day < 1 || lesson.day > 6) {
    return 'день поза діапазоном 1–6: ${lesson.day}';
  }
  if (lesson.minutes < 0 || lesson.minutes > 1439) {
    return 'час поза діапазоном 00:00–23:59: ${lesson.minutes} хв';
  }
  return null;
}

Map<String, List<Lesson>> byTeacher(Iterable<Lesson> lessons) =>
    lessons.fold(<String, List<Lesson>>{}, (groups, lesson) {
      groups.putIfAbsent(lesson.teacher, () => []).add(lesson);
      return groups;
    });

List<Lesson> sortLessons(
  Iterable<Lesson> lessons, {
  SortBy by = SortBy.schedule,
  bool descending = false,
}) {
  int compare(Lesson first, Lesson second) => switch (by) {
    SortBy.schedule =>
      first.day != second.day
          ? first.day.compareTo(second.day)
          : first.minutes.compareTo(second.minutes),
    SortBy.subject => first.subject.compareTo(second.subject),
  };
  return [...lessons]..sort(
    (first, second) =>
        descending ? compare(second, first) : compare(first, second),
  );
}

bool Function(Lesson) byType(String type) =>
    (lesson) => lesson.type == type;

int Function() makeCounter() {
  var count = 0;
  return () => ++count;
}

String maskTeacher(String teacher) => teacher.replaceAllMapped(
  RegExp(r'^(\S)(\S+)(\S)(?=\s|$)'),
  (match) => '${match[1]}${'*' * (match[2]?.length ?? 0)}${match[3]}',
);

int ageInDays(Lesson lesson, DateTime now) =>
    now.difference(lesson.added).inDays;

Map<int, List<Lesson>> groupByDay(Iterable<Lesson> lessons) =>
    lessons.fold(<int, List<Lesson>>{}, (groups, lesson) {
      groups.putIfAbsent(lesson.day, () => []).add(lesson);
      return groups;
    });

String report(Iterable<Lesson> lessons) {
  final list = lessons.toList();
  final buffer = StringBuffer('Звіт розкладу\n');
  if (list.isEmpty) {
    buffer.writeln('Порожня вибірка: занять немає.');
    return buffer.toString();
  }

  for (final lesson in sortLessons(list)) {
    final hour = lesson.minutes ~/ 60;
    final minute = lesson.minutes % 60;
    buffer.writeln(
      'День ${lesson.day}, '
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}, '
      '${lesson.subject}, ${lesson.teacher}, ${lesson.type}, ауд. ${lesson.room}',
    );
  }

  final minutes = list.fold<int>(0, (sum, lesson) => sum + lesson.minutes);
  buffer.writeln('Кількість занять: ${list.length}');
  buffer.writeln(
    'Середній час початку: ${(minutes / list.length).round()} хв від півночі',
  );
  return buffer.toString();
}
