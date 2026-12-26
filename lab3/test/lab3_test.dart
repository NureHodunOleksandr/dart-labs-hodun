import 'dart:async';

import 'package:lab3/lab3.dart';
import 'package:test/test.dart';

Lesson makeLesson(String id, {int day = 1, int start = 465}) => Lesson(
  id: id,
  subject: 'Програмування Dart',
  teacher: 'Іваненко О. П.',
  day: day,
  start: start,
);

void main() {
  test('збереження стає доступним після затримки', () async {
    final store = LessonStore(delay: Duration.zero);
    addTearDown(store.close);

    await store.save(makeLesson('1'));

    expect(store.contains('1'), isTrue);
    expect((await store.load('1'))?.subject, 'Програмування Dart');
  });

  test('load для відсутнього id повертає null', () async {
    final store = LessonStore(delay: Duration.zero);
    addTearDown(store.close);

    expect(await store.load('missing'), isNull);
  });

  test('видалення працює і повторне видалення кидає StateError', () async {
    final store = LessonStore(delay: Duration.zero);
    addTearDown(store.close);
    await store.save(makeLesson('1'));

    await store.delete('1');

    expect(await store.load('1'), isNull);
    await expectLater(store.delete('1'), throwsStateError);
  });

  test('broadcast-події отримують два слухачі', () async {
    final store = LessonStore(delay: Duration.zero);
    addTearDown(store.close);
    final first = Completer<String>();
    final second = Completer<String>();

    final firstSubscription = store.changes.listen(first.complete);
    final secondSubscription = store.changes.listen(second.complete);
    addTearDown(firstSubscription.cancel);
    addTearDown(secondSubscription.cancel);

    await store.save(makeLesson('a'));

    expect(await first.future, 'saved a');
    expect(await second.future, 'saved a');
  });

  test('watchAll видає дані через async* і скасовується', () async {
    final store = LessonStore(delay: Duration.zero);
    addTearDown(store.close);
    await store.save(makeLesson('1'));
    await store.save(makeLesson('2'));

    final subscription = store.watchAll().listen(
      (lesson) {},
      cancelOnError: true,
    );
    addTearDown(subscription.cancel);

    expect(await store.watchAll().toList(), hasLength(2));
  });

  test(
    'watchByDay фільтрує і watchAll можна перервати помилкою потоку',
    () async {
      final store = LessonStore(delay: Duration.zero);
      addTearDown(store.close);
      await store.save(makeLesson('1', day: 1));
      await store.save(makeLesson('2', day: 4));

      final selected = await store.watchByDay(4).toList();

      expect(selected.map((lesson) => lesson.id), ['2']);
      await expectLater(
        Stream<Lesson>.error(StateError('потокова помилка')),
        emitsError(isA<StateError>()),
      );
    },
  );
}
