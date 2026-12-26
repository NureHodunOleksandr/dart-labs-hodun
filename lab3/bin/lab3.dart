import 'dart:async';
import 'dart:isolate';

import 'package:lab3/lab3.dart';

const latency = Duration(milliseconds: 500);
var globalCounter = 0;
const iterations = 100000;

Lesson lesson(String id) => Lesson(
  id: id,
  subject: 'Програмування Dart',
  teacher: 'Іваненко О. П.',
  day: 1,
  start: 465,
);

Future<void> _ok(String id) async {
  await Future<void>.delayed(latency);
}

Future<void> _fail() async {
  await Future<void>.delayed(latency);
  throw StateError('контрольована помилка');
}

int heavySum(int count) {
  var sum = 0;
  for (var i = 1; i <= count; i++) {
    sum = (sum + i) % 1000000007;
  }
  return sum;
}

Future<void> main() async {
  final store = LessonStore(delay: latency);
  await store.save(lesson('1'));
  print('Збережено: ${await store.load('1') != null}');

  print('--- Послідовно');
  final sequential = Stopwatch()..start();
  await _ok('1');
  await _ok('2');
  await _ok('3');
  print('Послідовне очікування: ${sequential.elapsedMilliseconds} мс');

  print('--- Одночасно');
  final parallel = Stopwatch()..start();
  await Future.wait([_ok('1'), _ok('2'), _ok('3')]);
  print('Future.wait: ${parallel.elapsedMilliseconds} мс');

  print('--- Помилки в групі');
  try {
    await Future.wait([_ok('1'), _fail(), _ok('3')]);
  } on StateError catch (error) {
    print('Future.wait: лише ${error.message}');
  }
  try {
    await (Future<void>.value(), _fail(), Future<void>.value()).wait;
  } on ParallelWaitError<dynamic, dynamic> catch (error) {
    print('.wait values: ${error.values}');
    print('.wait errors: ${error.errors}');
  }

  print('--- Неспіймана помилка');
  await runZonedGuarded(() async {
    try {
      unawaited(_fail());
      print('try завершився без catch');
    } on StateError {
      print('цей рядок не виконається');
    }
    await Future<void>.delayed(latency * 2);
  }, (error, _) => print('Перехопила лише зона: $error'));

  print('--- Потік');
  await for (final item in store.watchAll()) {
    print('Потік: ${item.id}');
  }

  print('--- Ізоляти');
  final stopwatch = Stopwatch()..start();
  heavySum(iterations);
  print('У головному ізоляті: ${stopwatch.elapsedMilliseconds} мс');
  stopwatch
    ..reset()
    ..start();
  await Isolate.run(() {
    globalCounter = 99;
    return heavySum(iterations);
  });
  print('Через Isolate.run: ${stopwatch.elapsedMilliseconds} мс');
  print('globalCounter у головному ізоляті: $globalCounter');

  await store.close();
}
