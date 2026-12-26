import 'package:lab2/lab2.dart';
import 'package:test/test.dart';

void main() {
  const line = 'Бази даних;Іваненко О. П.;лк;1;570;165';
  test('однакові заняття рівні', () {
    expect({Lesson.fromCsv(line), Lesson.fromCsv(line)}.length, equals(1));
  });
  test('пошкоджений рядок', () {
    expect(() => Lesson.fromCsv('a;b'), throwsFormatException);
  });
  test('накладка заборонена', () {
    final repo = Repository<Event>()..add(const Exam(1, 540, 'A'));
    expect(() => repo.add(const Exam(1, 540, 'B')), throwsStateError);
  });
}
