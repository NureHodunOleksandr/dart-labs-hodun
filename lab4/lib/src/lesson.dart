/// Заняття розкладу.
class Lesson {
  /// Створює заняття.
  const Lesson({
    required this.id,
    required this.subject,
    required this.teacher,
    required this.type,
    required this.day,
    required this.time,
    required this.room,
  });

  /// Відновлює з JSON; кидає [FormatException] для некоректних даних.
  factory Lesson.fromJson(Object? json) => switch (json) {
    {
      'id': final String id,
      'subject': final String subject,
      'teacher': final String teacher,
      'type': final String type,
      'day': final int day,
      'time': final String time,
      'room': final String room,
    }
        when day >= 1 &&
            day <= 6 &&
            id.isNotEmpty &&
            subject.isNotEmpty &&
            teacher.isNotEmpty &&
            room.isNotEmpty &&
            {'лк', 'пз', 'лб'}.contains(type) &&
            RegExp(r'^([01]?\d|2[0-3]):[0-5]\d$').hasMatch(time) =>
      Lesson(
        id: id,
        subject: subject,
        teacher: teacher,
        type: type,
        day: day,
        time: time,
        room: room,
      ),
    _ => throw const FormatException('Некоректне заняття'),
  };

  /// Ідентифікатор.
  final String id;

  /// Дисципліна.
  final String subject;

  /// Викладач.
  final String teacher;

  /// Тип: лк, пз або лб.
  final String type;

  /// День тижня, 1–6.
  final int day;

  /// Час початку, ГГ:ХХ.
  final String time;

  /// Аудиторія.
  final String room;

  /// Подання для JSON.
  Map<String, Object> toJson() => {
    'id': id,
    'subject': subject,
    'teacher': teacher,
    'type': type,
    'day': day,
    'time': time,
    'room': room,
  };
}

/// Розбирає JSON-масив занять.
List<Lesson> lessonsFromJson(Object? json) => switch (json) {
  final List<Object?> list => list.map(Lesson.fromJson).toList(),
  _ => throw const FormatException('Очікувався масив'),
};
