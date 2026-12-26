import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'lesson.dart';
import 'storage.dart';

Response _json(int statusCode, Object body) => Response(
  statusCode,
  body: jsonEncode(body),
  headers: const {'content-type': 'application/json; charset=utf-8'},
);

Handler buildHandler(Storage storage) {
  final router = Router()
    ..get('/items', (Request request) async {
      final dayText = request.url.queryParameters['day'];
      final day = dayText == null ? null : int.tryParse(dayText);
      if (dayText != null && day == null) {
        return _json(400, {'error': 'day має бути числом'});
      }
      final lessons = await storage.load();
      return _json(200, [
        for (final lesson in lessons)
          if (day == null || lesson.day == day) lesson.toJson(),
      ]);
    })
    ..get('/items/<id>', (Request request, String id) async {
      final lessons = await storage.load();
      for (final lesson in lessons) {
        if (lesson.id == id) return _json(200, lesson.toJson());
      }
      return _json(404, {'error': 'Не знайдено'});
    })
    ..post('/items', (Request request) async {
      try {
        final Lesson lesson;
        try {
          final body = (await request.readAsString()).trim().replaceFirst(
            '\ufeff',
            '',
          );
          lesson = Lesson.fromJson(jsonDecode(body));
        } on FormatException catch (error) {
          return _json(400, {'error': error.message});
        }

        final lessons = await storage.load();
        if (lessesIdExists(lessons, lesson.id)) {
          return _json(409, {'error': 'Повторний id'});
        }
        await storage.save([...lessons, lesson]);
        return _json(201, lesson.toJson());
      } on FormatException catch (error) {
        return _json(400, {'error': error.message});
      }
    });

  return (Request request) async => await router.call(request);
}

bool lessesIdExists(List<Lesson> lessons, String id) =>
    lessons.any((lesson) => lesson.id == id);
