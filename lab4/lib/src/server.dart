import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'lesson.dart';
import 'storage.dart';

Response _json(int status, Object body) => Response(
  status,
  body: jsonEncode(body),
  headers: {'content-type': 'application/json; charset=utf-8'},
);

String _webRoot() {
  var directory = Directory.current;
  while (true) {
    final direct = p.join(directory.path, 'web');
    if (Directory(direct).existsSync()) return direct;

    final nested = p.join(directory.path, 'lab4', 'web');
    if (Directory(nested).existsSync()) return nested;

    final parent = directory.parent;
    if (parent.path == directory.path) break;
    directory = parent;
  }

  return p.join(Directory.current.path, 'web');
}

String _contentType(String path) => switch (p.extension(path).toLowerCase()) {
  '.html' => 'text/html; charset=utf-8',
  '.css' => 'text/css; charset=utf-8',
  '.js' => 'application/javascript; charset=utf-8',
  '.json' => 'application/json; charset=utf-8',
  '.svg' => 'image/svg+xml',
  '.png' => 'image/png',
  '.jpg' || '.jpeg' => 'image/jpeg',
  '.ico' => 'image/x-icon',
  _ => 'application/octet-stream',
};

Future<Response> _static(Request request, [String? webRoot]) async {
  final root = p.normalize(webRoot ?? _webRoot());
  final relative = request.url.path == '/' || request.url.path.isEmpty
      ? 'index.html'
      : request.url.path.startsWith('/')
      ? request.url.path.substring(1)
      : request.url.path;
  final filePath = p.normalize(p.join(root, relative));
  if (filePath != root && !p.isWithin(root, filePath)) {
    return Response.notFound('Not Found');
  }

  final file = File(filePath);
  if (!await file.exists()) return Response.notFound('Not Found');
  return Response.ok(
    await file.readAsBytes(),
    headers: {
      'content-type': _contentType(filePath),
      'cache-control': 'no-cache',
    },
  );
}

/// Створює обробник запитів із журналюванням.
Handler buildHandler(Storage storage, {String? webRoot}) {
  Future<void> postQueue = Future<void>.value();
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
    ..post('/items', (Request request) {
      final operation = postQueue.then((_) async {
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
      postQueue = operation.then<void>(
        (_) {},
        onError: (Object error, StackTrace stackTrace) {},
      );
      return operation;
    });
  Future<Response> apiAndStatic(Request request) async {
    var path = request.url.path;
    if (path.startsWith('/')) path = path.substring(1);
    if (path.isEmpty ||
        path == 'index.html' ||
        path.startsWith('css/') ||
        path.startsWith('js/') ||
        path.startsWith('assets/')) {
      return _static(request, webRoot);
    }

    return await router.call(request);
  }

  return const Pipeline().addMiddleware(logRequests()).addHandler(apiAndStatic);
}
