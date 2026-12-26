import 'dart:async';

class Lesson {
  const Lesson({
    required this.id,
    required this.subject,
    required this.teacher,
    required this.day,
    required this.start,
  });

  final String id;
  final String subject;
  final String teacher;
  final int day;
  final int start;
}

class LessonStore {
  LessonStore({this.delay = const Duration(milliseconds: 500)});

  final Duration delay;
  final Map<String, Lesson> _data = {};
  final StreamController<String> _events = StreamController<String>.broadcast();

  Stream<String> get changes => _events.stream;

  bool contains(String id) => _data.containsKey(id);

  Future<void> save(Lesson lesson) async {
    await Future<void>.delayed(delay);
    _data[lesson.id] = lesson;
    _events.add('saved ${lesson.id}');
  }

  Future<Lesson?> load(String id) async {
    await Future<void>.delayed(delay);
    return _data[id];
  }

  Future<void> delete(String id) async {
    await Future<void>.delayed(delay);
    if (_data.remove(id) == null) {
      throw StateError('Немає заняття $id');
    }
    _events.add('deleted $id');
  }

  Stream<Lesson> watchAll() async* {
    for (final lesson in [..._data.values]) {
      await Future<void>.delayed(delay);
      yield lesson;
    }
  }

  Stream<Lesson> watchByDay(int day) async* {
    yield* watchAll()
        .where((lesson) => lesson.day == day)
        .map((lesson) => lesson);
  }

  Future<void> close() => _events.close();
}
