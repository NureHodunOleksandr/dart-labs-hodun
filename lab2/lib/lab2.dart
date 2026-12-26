/// Об'єктна модель розкладу занять.
library;

/// Тип заняття з людською назвою.
enum LessonType {
  /// Лекція.
  lecture('лк', 'Лекція'),

  /// Практичне заняття.
  practice('пз', 'Практичне'),

  /// Лабораторна робота.
  lab('лб', 'Лабораторна');

  const LessonType(this.code, this.title);

  /// Коротке позначення.
  final String code;

  /// Повна назва.
  final String title;

  /// Знаходить тип за позначенням.
  static LessonType parse(String code) => values.firstWhere(
    (t) => t.code == code,
    orElse: () => throw FormatException('Невідомий тип: $code'),
  );
}

/// Будь-що, що має час у тижні.
abstract class Scheduled {
  /// Константний базовий конструктор.
  const Scheduled();

  /// День тижня, 1–6.
  int get day;

  /// Початок у хвилинах від півночі.
  int get start;
}

/// Порівняння та форматування часу для [Scheduled].
mixin Timetabled on Scheduled {
  /// Чи збігається час з [other].
  bool clashesWith(Scheduled other) => day == other.day && start == other.start;

  /// Час початку як ГГ:ХХ.
  String get startText =>
      '${'${start ~/ 60}'.padLeft(2, '0')}:'
      '${'${start % 60}'.padLeft(2, '0')}';
}

/// Незмінне заняття (первинний конструктор Dart 3.13).
class const Lesson({
  /// Дисципліна.
  required final String subject,

  /// Викладач.
  required final String teacher,

  /// Тип.
  required final LessonType type,

  /// День тижня.
  @override required final int day,

  /// Початок у хвилинах.
  @override required final int start,

  /// Аудиторія.
  required final String room,
}) extends Scheduled with Timetabled {
  /// Розбирає рядок `дисципліна;викладач;тип;день;хвилини;аудиторія`.
  factory fromCsv(String line) {
    final f = line.split(';');
    if (f.length != 6) throw const FormatException('Потрібно 6 полів');
    return Lesson(
      subject: f[0],
      teacher: f[1],
      type: LessonType.parse(f[2]),
      day: int.parse(f[3]),
      start: int.parse(f[4]),
      room: f[5],
    );
  }

  /// Повертає однаковий екземпляр для однакових рядків.
  factory cached(String line) =>
      _cache.putIfAbsent(line, () => Lesson.fromCsv(line));

  static final Map<String, Lesson> _cache = {};

  /// Чи це ранкова пара.
  bool get isMorning => start < 12 * 60;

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

  @override
  String toString() => '$subject (${type.code}), день $day, ауд. $room';
}

/// Подія розкладу.
sealed class Event extends Scheduled with Timetabled {
  const Event(this.day, this.start);

  @override
  final int day;

  @override
  final int start;

  /// Опис події.
  String describe();
}

/// Заняття в розкладі.
final class LessonEvent extends Event {
  /// Створює подію з [lesson].
  LessonEvent(this.lesson) : super(lesson.day, lesson.start);

  /// Заняття.
  final Lesson lesson;

  @override
  String describe() => '$startText $lesson';
}

/// Консультація.
final class Consultation extends Event {
  /// Створює консультацію.
  const Consultation(super.day, super.start, this.teacher);

  /// Викладач.
  final String teacher;

  @override
  String describe() => '$startText консультація, $teacher';
}

/// Іспит.
final class Exam extends Event {
  /// Створює іспит.
  const Exam(super.day, super.start, this.subject);

  /// Дисципліна.
  final String subject;

  @override
  String describe() => '$startText іспит, $subject';
}

/// Пріоритет події; `default` свідомо відсутній.
int priority(Event event) => switch (event) {
  Exam() => 3,
  LessonEvent(lesson: Lesson(type: final t)) when t == LessonType.lab => 2,
  LessonEvent() => 1,
  Consultation() => 0,
};

/// Корисні операції над подіями.
extension EventList on Iterable<Event> {
  /// Події вказаного дня за часом.
  List<Event> onDay(int day) =>
      where((e) => e.day == day).toList()
        ..sort((a, b) => a.start.compareTo(b.start));
}

/// Сховище подій будь-якого підтипу [Scheduled].
class Repository<T extends Scheduled> {
  final List<T> _items = [];

  /// Усі елементи без можливості зміни.
  List<T> get items => List.unmodifiable(_items);

  /// Додає елемент; кидає [StateError] у разі накладки.
  void add(T item) {
    if (_items.any((i) => i.day == item.day && i.start == item.start)) {
      throw StateError('Накладка у розкладі');
    }
    _items.add(item);
  }

  /// Кількість занять і перший день; для порожнього сховища день `null`.
  ({int count, int? firstDay}) stats() => (
    count: _items.length,
    firstDay: _items.isEmpty
        ? null
        : _items.map((i) => i.day).reduce((a, b) => a < b ? a : b),
  );
}
