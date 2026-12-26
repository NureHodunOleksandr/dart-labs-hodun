/// Розбір, перевірка та агрегація записів розкладу занять (без класів).
library;

/// Заняття як іменований запис.
typedef Lesson = ({
  String subject,
  String teacher,
  String type,
  int day,
  int minutes,
  String room,
  DateTime added,
});

/// Результат розбору: або [lesson], або текст помилки [error].
typedef ParseResult = ({Lesson? lesson, String? error});

/// Кількість полів у рядку.
const fieldCount = 7;

/// Допустимі типи занять.
const lessonTypes = {'лк', 'пз', 'лб'};

/// Перший і останній навчальний день (1 — понеділок).
const firstDay = 1, lastDay = 6;

/// Найраніший і найпізніший початок заняття у хвилинах від півночі.
const earliestStart = 7 * 60 + 45, latestStart = 19 * 60;

final _time = RegExp(r'^(?<hour>\d{1,2}):(?<minute>\d{2})$');

/// Вхідні дані: дисципліна;викладач;тип;день;час;аудиторія;дата внесення.
const rawLines = <String>[
  'Програмування Dart;Баличев М. Д.;лк;1;07:45;287;2026-09-01',
  'Програмування Dart;Баличев М. Д.;лб;3;11:15;164;2026-09-01',
  'Бази даних;Іваненко О. П.;лк;1;09:30;165;2026-09-02',
  'Бази даних;Іваненко О. П.;лб;4;13:10;272;2026-09-02',
  'Операційні системи;Петренко І. В.;лк;2;07:45;322;2026-09-03',
  'Операційні системи;Петренко І. В.;пз;5;11:15;324;2026-09-03',
  'Комп’ютерні мережі;Сидоренко Н. А.;лк;2;09:30;133;2026-09-04',
  'Комп’ютерні мережі;Сидоренко Н. А.;лб;5;14:55;135;2026-09-04',
  'Теорія ймовірностей;Коваль С. М.;лк;3;07:45;201;2026-09-05',
  'Теорія ймовірностей;Коваль С. М.;пз;3;09:30;203;2026-09-05',
  'Англійська мова;Мельник Т. О.;пз;4;09:30;410;2026-09-07',
  'Фізичне виховання;Бондар В. І.;пз;6;11:15;1;2026-09-07',
  'Бази даних;Іваненко О. П.;пз;1;11:15;165',
  'Філософія;Шевчук Л. Г.;семінар;2;11:15;210;2026-09-08',
  'Філософія;Шевчук Л. Г.;лк;понеділок;11:15;210;2026-09-08',
  'Економіка;Ткаченко Р. Б.;лк;4;25-00;305;2026-09-08',
];

/// Розбирає один рядок; для пошкоджених даних повертає опис помилки.
ParseResult parseLine(String line) {
  ParseResult fail(String message) => (lesson: null, error: message);
  final fields = line.split(';').map((f) => f.trim()).toList();
  if (fields.length != fieldCount) {
    return fail('очікувалося $fieldCount полів, отримано ${fields.length}');
  }
  if (fields.any((f) => f.isEmpty)) return fail('порожнє поле');
  final [subject, teacher, type, dayText, timeText, room, dateText] = fields;
  if (!lessonTypes.contains(type)) return fail('невідомий тип "$type"');
  final day = int.tryParse(dayText);
  if (day == null) return fail('день не є числом: "$dayText"');
  final match = _time.firstMatch(timeText);
  if (match == null) return fail('некоректний формат часу: "$timeText"');
  final hour = int.tryParse(match.namedGroup('hour') ?? '') ?? 0;
  final minute = int.tryParse(match.namedGroup('minute') ?? '') ?? 0;
  if (hour > 23 || minute > 59) return fail('неіснуючий час: "$timeText"');
  final added = DateTime.tryParse(dateText);
  if (added == null) return fail('некоректна дата: "$dateText"');
  return (
    lesson: (
      subject: subject,
      teacher: teacher,
      type: type,
      day: day,
      minutes: hour * 60 + minute,
      room: room,
      added: added,
    ),
    error: null,
  );
}

/// Повертає перелік порушень діапазонів значень.
List<String> validate(Lesson lesson) => [
  if (lesson.day < firstDay || lesson.day > lastDay) 'день поза 1–6',
  if (lesson.minutes < earliestStart || lesson.minutes > latestStart)
    'час поза 07:45–19:00',
];

/// Форматує хвилини від півночі як ГГ:ХХ.
String formatTime(int minutes) =>
    '${'${minutes ~/ 60}'.padLeft(2, '0')}:${'${minutes % 60}'.padLeft(2, '0')}';

/// Маскує прізвище, лишаючи першу й останню літери.
String maskTeacher(String teacher) => teacher.replaceAllMapped(
  RegExp(r'^(\S)(\S+)(\S)(?=\s|$)'),
  (m) => '${m[1]}${'*' * (m[2]?.length ?? 0)}${m[3]}',
);

/// Вік запису в днях на момент [now].
int ageInDays(Lesson lesson, DateTime now) =>
    now.difference(lesson.added).inDays;

/// Створює предикат для відбору занять заданого [type] (замикання).
bool Function(Lesson) byType(String type) =>
    (lesson) => lesson.type == type;

/// Створює лічильник; кожен виклик повертає наступне число (замикання).
int Function() makeCounter() {
  var count = 0;
  return () => ++count;
}

/// Групує заняття за викладачем.
Map<String, List<Lesson>> byTeacher(Iterable<Lesson> lessons) =>
    lessons.fold(<String, List<Lesson>>{}, (groups, lesson) {
      groups.putIfAbsent(lesson.teacher, () => []).add(lesson);
      return groups;
    });

/// Критерій сортування.
enum SortBy {
  /// За днем і часом.
  schedule,

  /// За назвою дисципліни.
  subject,
}

/// Повертає відсортовану копію списку.
List<Lesson> sortLessons(
  Iterable<Lesson> lessons, {
  SortBy by = SortBy.schedule,
  bool descending = false,
}) {
  int compare(Lesson a, Lesson b) => switch (by) {
    SortBy.schedule =>
      a.day != b.day ? a.day.compareTo(b.day) : a.minutes.compareTo(b.minutes),
    SortBy.subject => a.subject.compareTo(b.subject),
  };
  return [...lessons]
    ..sort((a, b) => descending ? compare(b, a) : compare(a, b));
}

/// Будує текстовий звіт.
String formatReport(
  Iterable<Lesson> lessons, {
  String title = 'Розклад занять',
  bool maskNames = false,
}) {
  final buffer = StringBuffer()..writeln(title);
  for (final l in lessons) {
    final name = maskNames ? maskTeacher(l.teacher) : l.teacher;
    buffer.writeln(
      'День ${l.day} ${formatTime(l.minutes)} ${l.subject} '
      '(${l.type}), ауд. ${l.room}, $name',
    );
  }
  return buffer.toString();
}
