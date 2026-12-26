import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'lesson.dart';

/// Файл бази за замовчуванням.
final defaultDbPath = p.join('data', 'db.json');

/// Зберігає заняття у JSON-файлі.
class Storage {
  /// Створює сховище над файлом [path].
  Storage(this.path);

  /// Шлях до файлу.
  final String path;

  Future<void> _writeQueue = Future<void>.value();

  /// Читає всі заняття; якщо файлу немає, повертає порожній список.
  Future<List<Lesson>> load() async {
    await _writeQueue;
    final file = File(path);
    if (!await file.exists()) return [];
    return lessonsFromJson(jsonDecode(await file.readAsString()));
  }

  /// Перезаписує файл.
  Future<void> save(List<Lesson> lessons) async {
    final operation = _writeQueue.then((_) async {
      final file = File(path);
      await file.parent.create(recursive: true);
      await file.writeAsString(
        jsonEncode([for (final l in lessons) l.toJson()]),
        flush: true,
      );
    });
    _writeQueue = operation.catchError((Object _) {});
    return operation;
  }
}

/// Рахує рядки великого файлу потоково.
Future<int> countLines(String path) =>
    File(path)
        .openRead()
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .fold(0, (count, _) => count + 1);
