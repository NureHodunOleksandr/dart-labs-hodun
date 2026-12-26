import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab4/lab4.dart';
import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

String findWebRoot() {
  var directory = Directory.current;
  while (true) {
    final direct = p.join(directory.path, 'web');
    if (Directory(direct).existsSync()) return direct;
    final nested = p.join(directory.path, 'lab4', 'web');
    if (Directory(nested).existsSync()) return nested;
    if (directory.parent.path == directory.path) break;
    directory = directory.parent;
  }
  throw StateError('Не знайдено каталог web');
}

void main() {
  const lesson = Lesson(
    id: '1',
    subject: 'Dart',
    teacher: 'Т',
    type: 'лк',
    day: 1,
    time: '07:45',
    room: '287',
  );
  final url = Uri.parse('http://test/items');

  group('модель і CLI', () {
    test('toJson/fromJson', () {
      expect(Lesson.fromJson(lesson.toJson()).subject, equals('Dart'));
    });
    test('некоректний JSON', () {
      expect(() => Lesson.fromJson({'id': 1}), throwsFormatException);
    });

    test('відкидає порожні поля та невідомий тип', () {
      expect(
        () =>
            Lesson.fromJson({...lesson.toJson(), 'subject': '', 'type': 'сем'}),
        throwsFormatException,
      );
    });

    test('відкидає некоректний час і день', () {
      expect(
        () => Lesson.fromJson({...lesson.toJson(), 'time': '25:70'}),
        throwsFormatException,
      );
      expect(
        () => Lesson.fromJson({...lesson.toJson(), 'day': 7}),
        throwsFormatException,
      );
    });
    test('розбір аргументів', () {
      final args = buildParser().parse(['serve', '--port', '9']);
      expect(args.command?.option('port'), equals('9'));
    });
  });

  group('сховище, клієнт, сервіс', () {
    late Directory dir;
    late Storage storage;
    late Handler handler;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp();
      storage = Storage(p.join(dir.path, 'db.json'));
      await storage.save([lesson]);
      handler = buildHandler(storage, webRoot: findWebRoot());
    });
    tearDown(() => dir.delete(recursive: true));

    Future<Response> send(String method, String path, [String? body]) async =>
        handler(
          Request(method, Uri.parse('http://localhost$path'), body: body),
        );

    test('кореневий маршрут віддає вебінтерфейс', () async {
      final response = await send('GET', '/');
      expect(response.statusCode, equals(200));
      expect(response.headers['content-type'], contains('text/html'));
      expect(await response.readAsString(), contains('Розклад занять'));
    });

    test('статичні CSS і JavaScript доступні', () async {
      final css = await send('GET', '/css/style.css');
      final js = await send('GET', '/js/app.js');
      expect(css.statusCode, equals(200));
      expect(js.statusCode, equals(200));
      expect(css.headers['content-type'], contains('text/css'));
      expect(js.headers['content-type'], contains('application/javascript'));
    });

    test('порожнє тіло і відсутні поля POST повертають 400', () async {
      expect((await send('POST', '/items', '')).statusCode, equals(400));
      expect(
        (await send('POST', '/items', jsonEncode({'id': 'x'}))).statusCode,
        equals(400),
      );
    });

    test('некоректні type, time і day POST повертають 400', () async {
      expect(
        (await send(
          'POST',
          '/items',
          jsonEncode({...lesson.toJson(), 'id': 'bad-type', 'type': 'сем'}),
        )).statusCode,
        equals(400),
      );
      expect(
        (await send(
          'POST',
          '/items',
          jsonEncode({...lesson.toJson(), 'id': 'bad-time', 'time': '25:70'}),
        )).statusCode,
        equals(400),
      );
    });

    test('невідомий маршрут повертає 404', () async {
      expect((await send('GET', '/unknown')).statusCode, equals(404));
    });

    test('одночасні save серіалізують останній повний стан', () async {
      final second = {...lesson.toJson(), 'id': '2', 'subject': 'БД'};
      await Future.wait([
        storage.save([lesson]),
        storage.save([lesson, Lesson.fromJson(second)]),
      ]);
      expect((await storage.load()).length, equals(2));
    });

    test('завантаження з файлу', () async {
      expect((await storage.load()).length, equals(1));
    });
    test('підрахунок рядків', () async {
      final file = File(p.join(dir.path, 'a.txt'));
      await file.writeAsString('a\nb\n');
      expect(await countLines(file.path), equals(2));
    });
    test('клієнт розбирає відповідь', () async {
      final client = MockClient(
        (_) async => http.Response.bytes(
          utf8.encode(jsonEncode([lesson.toJson()])),
          200,
        ),
      );
      expect((await fetchLessons(client, url)).length, equals(1));
    });
    test('клієнт: статус 500', () async {
      final client = MockClient((_) async => http.Response('', 500));
      await expectLater(
        fetchLessons(client, url),
        throwsA(isA<HttpStatusException>()),
      );
    });
    test('GET із фільтром', () async {
      final response = await send('GET', '/items?day=2');
      expect(await response.readAsString(), equals('[]'));
    });
    test('GET 404', () async {
      expect((await send('GET', '/items/9')).statusCode, equals(404));
    });
    test('POST 400', () async {
      expect((await send('POST', '/items', '{')).statusCode, equals(400));
    });
    test('два одночасні POST зберігають обидва записи', () async {
      final second = {...lesson.toJson(), 'id': '2', 'subject': 'БД'};
      final firstResponse = send(
        'POST',
        '/items',
        jsonEncode({...lesson.toJson(), 'id': 'x'}),
      );
      final secondResponse = send('POST', '/items', jsonEncode(second));

      final responses = await Future.wait([firstResponse, secondResponse]);

      expect(
        responses.map((response) => response.statusCode),
        everyElement(201),
      );
      expect((await storage.load()).length, equals(3));
    });

    test('POST 201', () async {
      final body = jsonEncode({...lesson.toJson(), 'id': '2'});
      expect((await send('POST', '/items', body)).statusCode, equals(201));
    });
  });
}
