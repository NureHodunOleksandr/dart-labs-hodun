import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'lesson.dart';
import 'storage.dart';

Response _json(int status, Object body) => Response(
  status,
  body: jsonEncode(body),
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Створює обробник запитів із журналюванням.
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
        for (final l in lessons)
          if (day == null || l.day == day) l.toJson(),
      ]);
    })
    ..get('/items/<id>', (Request request, String id) async {
      final found = (await storage.load()).where((l) => l.id == id);
      return found.isEmpty
          ? _json(404, {'error': 'Не знайдено'})
          : _json(200, found.first.toJson());
    })
    ..post('/items', (Request request) async {
      try {
        final lesson = Lesson.fromJson(
          jsonDecode(await request.readAsString()),
        );
        final lessons = await storage.load();
        if (lessons.any((l) => l.id == lesson.id)) {
          return _json(409, {'error': 'Такий id вже є'});
        }
        await storage.save([...lessons, lesson]);
        return _json(201, lesson.toJson());
      } on FormatException catch (e) {
        return _json(400, {'error': e.message});
      }
    });
  return const Pipeline().addMiddleware(logRequests()).addHandler(router.call);
}
