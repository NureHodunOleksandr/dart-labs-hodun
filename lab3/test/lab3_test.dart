import 'package:lab3/lab3.dart';
import 'package:test/test.dart';

void main() {
  group('LessonStore', () {
    late LessonStore store;
    const a = (id: 'a', subject: 'Dart', day: 1);
    const b = (id: 'b', subject: 'БД', day: 2);

    setUp(() => store = LessonStore(delay: Duration.zero));

    test('save і load', () async {
      await store.save(a);
      expect(await store.load('a'), equals(a));
    });
    test('load відсутнього', () async {
      expect(await store.load('x'), isNull);
    });
    test('delete видаляє', () async {
      await store.save(a);
      await store.delete('a');
      expect(await store.load('a'), isNull);
    });
    test('delete відсутнього кидає помилку', () async {
      await expectLater(store.delete('x'), throwsStateError);
    });
    test('порядок watchAll', () async {
      await store.save(a);
      await store.save(b);
      await expectLater(store.watchAll(), emitsInOrder([a, b]));
    });
    test('порядок подій', () async {
      final events = store.changes.take(2).toList();
      await store.save(a);
      await store.delete('a');
      expect(await events, equals(['saved a', 'deleted a']));
    });
  });
}
