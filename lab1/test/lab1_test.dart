import 'package:lab1/lab1.dart';
import 'package:test/test.dart';

void main() {
  test('коректний рядок розбирається', () {
    expect(parseLine(rawLines.first).lesson?.minutes, equals(465));
  });
  test('пошкоджені рядки дають помилку', () {
    final broken = rawLines.where((l) => parseLine(l).error != null);
    expect(broken.length, equals(4));
  });
  test('прізвище маскується', () {
    expect(maskTeacher('Коваль С. М.'), equals('К****ь С. М.'));
  });
}
