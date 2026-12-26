class Lesson {
  const Lesson({
    required this.id,
    required this.subject,
    required this.teacher,
    required this.type,
    required this.day,
    required this.time,
    required this.room,
  });

  final String id;
  final String subject;
  final String teacher;
  final String type;
  final int day;
  final String time;
  final String room;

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
            <String>{'лк', 'пз', 'лб'}.contains(type) &&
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

  Map<String, Object> toJson() => {
    'id': id,
    'subject': subject,
    'teacher': teacher,
    'type': type,
    'day': day,
    'time': time,
    'room': room,
  };

  @override
  bool operator ==(Object other) =>
      other is Lesson &&
      other.id == id &&
      other.subject == subject &&
      other.teacher == teacher &&
      other.type == type &&
      other.day == day &&
      other.time == time &&
      other.room == room;

  @override
  int get hashCode => Object.hash(id, subject, teacher, type, day, time, room);
}
