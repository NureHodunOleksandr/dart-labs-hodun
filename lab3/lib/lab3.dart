/// Асинхронний доступ до розкладу занять.
library;

import 'dart:async';

/// Заняття.
typedef Lesson = ({String id, String subject, int day});

/// Затримка, що імітує мережу або диск.
const latency = Duration(milliseconds: 500);

/// Асинхронне сховище занять.
class LessonStore {
  /// Створює сховище із затримкою [delay].
  LessonStore({this.delay = latency});

  /// Затримка кожної операції.
  final Duration delay;

  final Map<String, Lesson> _data = {};
  final _events = StreamController<String>.broadcast();

  /// Події про зміни (широкомовний потік).
  Stream<String> get changes => _events.stream;

  /// Чи вже збережено заняття [id].
  bool contains(String id) => _data.containsKey(id);

  /// Зберігає [lesson].
  Future<void> save(Lesson lesson) async {
    await Future<void>.delayed(delay);
    _data[lesson.id] = lesson;
    _events.add('saved ${lesson.id}');
  }

  /// Повертає заняття або `null`.
  Future<Lesson?> load(String id) async {
    await Future<void>.delayed(delay);
    return _data[id];
  }

  /// Видаляє заняття; кидає [StateError], якщо його немає.
  Future<void> delete(String id) async {
    await Future<void>.delayed(delay);
    if (_data.remove(id) == null) throw StateError('Немає заняття $id');
    _events.add('deleted $id');
  }

  /// Ліниво видає заняття з інтервалом [delay].
  Stream<Lesson> watchAll() async* {
    print('[генератор] старт');
    for (final lesson in [..._data.values]) {
      await Future<void>.delayed(delay);
      yield lesson;
    }
  }

  /// Закриває потік подій.
  Future<void> close() => _events.close();
}

/// Важке синхронне обчислення.
int heavySum(int n) {
  var sum = 0;
  for (var i = 0; i < n; i++) {
    sum = (sum + i) % 1000000007;
  }
  return sum;
}
