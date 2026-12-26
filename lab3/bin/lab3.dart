import 'dart:async';
import 'dart:isolate';

import 'package:lab3/lab3.dart';

/// Лічильник для демонстрації ізоляції пам'яті.
int globalCounter = 0;

const _iterations = 200000000;

Future<String> _ok() => Future.delayed(latency, () => 'успіх');

Future<String> _fail() =>
    Future.delayed(latency, () => throw StateError('збій'));

Stream<int> _withError() async* {
  yield 1;
  yield* Stream<int>.error(StateError('помилка в потоці'));
  yield 3;
}

Future<void> main() async {
  final store = LessonStore();
  const a = (id: 'a', subject: 'Dart', day: 1);
  const b = (id: 'b', subject: 'Бази даних', day: 2);

  print('--- Забутий await');
  // Навмисна помилка для демонстрації.
  // ignore: unawaited_futures, discarded_futures
  store.save(a);
  print('Одразу після save збережено: ${store.contains('a')}');
  await store.save(b);
  print('Після очікування: ${store.contains('a')}');

  print('--- Послідовно і одночасно');
  final watch = Stopwatch()..start();
  await _ok();
  await _ok();
  await _ok();
  print('Послідовно: ${watch.elapsedMilliseconds} мс');
  watch.reset();
  await Future.wait([_ok(), _ok(), _ok()]);
  print('Одночасно: ${watch.elapsedMilliseconds} мс');

  print('--- Помилки в групі');
  try {
    await Future.wait([_ok(), _fail(), _ok()]);
  } on StateError catch (e) {
    print('Future.wait: лише ${e.message}');
  }
  try {
    await (_ok(), _fail(), _ok()).wait;
  } on ParallelWaitError catch (e) {
    print('.wait values: ${e.values}');
    print('.wait errors: ${e.errors}');
  }

  print('--- Неспіймана помилка');
  await runZonedGuarded(() async {
    try {
      // ignore: unawaited_futures
      _fail();
      print('try завершився без catch');
    } on StateError {
      print('цей рядок не виконається');
    }
    await Future<void>.delayed(latency * 2);
  }, (e, _) => print('Перехопила лише зона: $e'));

  print('--- async* і лінивість');
  final stream = store.watchAll();
  print('потік створено, підписки ще немає');
  await for (final lesson in stream) {
    print(lesson.subject);
  }

  print('--- StreamController і StreamSubscription');
  final controller = StreamController<String>()
    ..add('перенесено')
    ..add('скасовано')
    ..add('відновлено');
  final StreamSubscription<String> sub = controller.stream.listen(print);
  await Future<void>.delayed(latency);
  try {
    controller.stream.listen(print);
  } on StateError catch (e) {
    print('Друга підписка: ${e.message}');
  }
  await sub.cancel();

  print('--- Помилка всередині потоку');
  try {
    await for (final v in _withError()) {
      print('await for: $v');
    }
  } on StateError catch (e) {
    print('await for перервано: ${e.message}');
  }
  final done = Completer<void>();
  _withError().listen(
    (v) => print('listen: $v'),
    onError: (Object e) => print('listen onError: $e'),
    onDone: done.complete,
    cancelOnError: false,
  );
  await done.future;

  print('--- Широкомовний потік і конвеєр');
  final pipeline = store.changes
      .where((e) => e.startsWith('saved'))
      .map((e) => e.toUpperCase())
      .take(2);
  final first = pipeline.toList();
  final second = store.changes.take(2).toList();
  await store.save(a);
  await store.save(b);
  print(await first);
  print(await second);

  print('--- Ізоляти');
  watch.reset();
  heavySum(_iterations);
  print('У головному ізоляті: ${watch.elapsedMilliseconds} мс');
  watch.reset();
  await Isolate.run(() {
    globalCounter = 99;
    return heavySum(_iterations);
  });
  print('Через Isolate.run: ${watch.elapsedMilliseconds} мс');
  print('globalCounter у головному ізоляті: $globalCounter');
  await store.close();
}
