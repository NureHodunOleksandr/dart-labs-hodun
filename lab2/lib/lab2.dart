enum LessonType {
  lecture('лк', 'Лекція'),
  practice('пз', 'Практичне'),
  lab('лб', 'Лабораторна');

  const LessonType(this.code, this.title);
  final String code;
  final String title;

  static LessonType parse(String code) => values.firstWhere(
    (type) => type.code == code,
    orElse: () => throw FormatException('Невідомий тип: $code'),
  );
}

abstract class Scheduled {
  const Scheduled();

  int get day;
  int get start;
}

mixin Timetabled on Scheduled {
  bool clashesWith(Scheduled other) => day == other.day && start == other.start;

  String get startText =>
      '${(start ~/ 60).toString().padLeft(2, '0')}:${(start % 60).toString().padLeft(2, '0')}';
}

class Lesson extends Scheduled with Timetabled {
  const Lesson({
    required this.subject,
    required this.teacher,
    required this.type,
    required this.day,
    required this.start,
    required this.room,
  });

  final String subject;
  final String teacher;
  final LessonType type;
  @override
  final int day;
  @override
  final int start;
  final String room;

  factory Lesson.fromCsv(String line) {
    final fields = line.split(';').map((field) => field.trim()).toList();
    if (fields.length != 6) throw const FormatException('Потрібно 6 полів');
    if (fields.any((field) => field.isEmpty)) {
      throw const FormatException('Порожнє поле');
    }

    final day = int.tryParse(fields[3]);
    final start = int.tryParse(fields[4]);
    if (day == null || day < 1 || day > 6) {
      throw FormatException('Невірний день: ${fields[3]}');
    }
    if (start == null || start < 0 || start > 1439) {
      throw FormatException('Невірний час: ${fields[4]}');
    }

    return Lesson(
      subject: fields[0],
      teacher: fields[1],
      type: LessonType.parse(fields[2]),
      day: day,
      start: start,
      room: fields[5],
    );
  }

  static final Map<String, Lesson> _cache = {};

  factory Lesson.cached(String line) =>
      _cache.putIfAbsent(line, () => Lesson.fromCsv(line));

  @override
  bool operator ==(Object other) =>
      other is Lesson &&
      other.subject == subject &&
      other.teacher == teacher &&
      other.type == type &&
      other.day == day &&
      other.start == start &&
      other.room == room;

  @override
  int get hashCode => Object.hash(subject, teacher, type, day, start, room);
}

sealed class Event extends Scheduled with Timetabled {
  const Event({required this.day, required this.start});

  @override
  final int day;
  @override
  final int start;

  String describe();
}

class LessonEvent extends Event {
  LessonEvent({required this.lesson})
    : super(day: lesson.day, start: lesson.start);

  final Lesson lesson;

  @override
  String describe() => '${lesson.subject}, ${lesson.startText}';
}

class Consultation extends Event {
  const Consultation({
    required this.teacher,
    required super.day,
    required super.start,
  });

  final String teacher;

  @override
  String describe() => 'Консультація з $teacher, $startText';
}

class Exam extends Event {
  const Exam({required this.subject, required super.day, required super.start});

  final String subject;

  @override
  String describe() => 'Іспит з $subject, $startText';
}

int priority(Event event) => switch (event) {
  Exam() => 3,
  LessonEvent(lesson: Lesson(type: final type)) when type == LessonType.lab =>
    2,
  LessonEvent() => 1,
  Consultation() => 0,
};

class Repository<T extends Scheduled> {
  final List<T> _items = [];

  List<T> get items => List<T>.unmodifiable(_items);

  void add(T item) {
    if (_items.any(
      (existing) => existing.day == item.day && existing.start == item.start,
    )) {
      throw StateError('Накладка у розкладі');
    }
    _items.add(item);
  }

  ({int count, int firstDay, int lastDay}) stats() {
    if (_items.isEmpty) {
      return (count: 0, firstDay: 0, lastDay: 0);
    }
    final days = _items.map((item) => item.day).toList()..sort();
    return (count: _items.length, firstDay: days.first, lastDay: days.last);
  }
}

extension EventList on Iterable<Event> {
  List<Event> onDay(int day) =>
      where((event) => event.day == day).toList()
        ..sort((first, second) => first.start.compareTo(second.start));
}
