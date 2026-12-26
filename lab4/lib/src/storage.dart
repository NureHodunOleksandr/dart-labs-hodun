import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'lesson.dart';

List<Lesson> lessonsFromJson(Object? json) {
  if (json is! List<Object?>) {
    throw const FormatException('Очікується JSON-масив');
  }
  return [for (final item in json) Lesson.fromJson(item)];
}

class Storage {
  Storage(this.path);

  final String path;
  Future<void> _writeQueue = Future<void>.value();

  Future<List<Lesson>> load() async {
    await _writeQueue;
    final file = File(path);
    if (!await file.exists()) return [];

    final lines = await file
        .openRead()
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .toList();
    if (lines.isEmpty) return [];
    return lessonsFromJson(jsonDecode(lines.join())).toList(growable: false);
  }

  Future<void> save(List<Lesson> lessons) {
    final operation = Completer<void>();
    final previous = _writeQueue;
    _writeQueue = operation.future;

    return () async {
      await previous;
      try {
        final file = File(path);
        await file.parent.create(recursive: true);
        final json = jsonEncode([
          for (final lesson in lessons) lesson.toJson(),
        ]);
        await file.writeAsString(json, flush: true);
        operation.complete();
      } catch (error, stackTrace) {
        operation.completeError(error, stackTrace);
        rethrow;
      }
    }();
  }
}
