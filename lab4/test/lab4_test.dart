import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab4/lab4.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

Lesson lesson({String id = '1', int day = 4, String time = '13:10'}) => Lesson(
  id: id,
  subject: 'Бази даних',
  teacher: 'Петренко Н. В.',
  type: 'лб',
  day: day,
  time: time,
  room: '272',
);

void main() {
  test('модель коректно перетворює JSON у обидва боки', () {
    final original = lesson();
    expect(Lesson.fromJson(original.toJson()), original);
  });

  test('модель відкидає некоректні поля і типи', () {
    expect(
      () => Lesson.fromJson({'id': '1', 'day': '4'}),
      throwsFormatException,
    );
  });

  test('Storage.save і повторне відкриття зберігають дані', () async {
    final directory = await Directory.systemTemp.createTemp('lab4-storage');
    addTearDown(() => directory.delete(recursive: true));
    final file = '${directory.path}/db.json';

    await Storage(file).save([lesson()]);

    expect((await Storage(file).load()).single.id, '1');
  });

  test('Storage.load повертає порожній список для відсутнього файла', () async {
    final directory = await Directory.systemTemp.createTemp('lab4-empty');
    addTearDown(directory.delete);

    expect(await Storage('${directory.path}/missing.json').load(), isEmpty);
  });

  test('конкурентні save серіалізуються чергою', () async {
    final directory = await Directory.systemTemp.createTemp('lab4-concurrent');
    addTearDown(() => directory.delete(recursive: true));
    final file = '${directory.path}/db.json';
    final storage = Storage(file);

    await Future.wait([
      storage.save([lesson(id: '1')]),
      storage.save([lesson(id: '1'), lesson(id: '2')]),
    ]);

    expect((await storage.load()).map((item) => item.id).toList(), ['1', '2']);
  });

  test('fetchLessons повертає модель із MockClient 200', () async {
    final client = MockClient(
      (request) async => http.Response(
        jsonEncode([lesson().toJson()]),
        200,
        headers: {'content-type': 'application/json'},
      ),
    );

    final result = await fetchLessons(client, Uri.parse('http://local/items'));

    expect(result.single.id, '1');
  });

  test('fetchLessons розрізняє неуспішний HTTP-статус', () async {
    final client = MockClient((request) async => http.Response('no', 503));

    await expectLater(
      fetchLessons(client, Uri.parse('http://local/items')),
      throwsA(isA<HttpStatusException>()),
    );
  });

  test('fetchLessons відкидає некоректне JSON-тіло', () async {
    final client = MockClient((request) async => http.Response('{', 200));

    await expectLater(
      fetchLessons(client, Uri.parse('http://local/items')),
      throwsFormatException,
    );
  });

  test('fetchLessons розрізняє транспортну відмову', () async {
    final client = MockClient((request) async {
      throw http.ClientException('відсутнє з’єднання');
    });

    await expectLater(
      fetchLessons(client, Uri.parse('http://local/items')),
      throwsA(isA<ClientException>()),
    );
  });

  test('GET /items і фільтр day повертають 200', () async {
    final directory = await Directory.systemTemp.createTemp('lab4-server');
    addTearDown(() => directory.delete(recursive: true));
    final storage = Storage('${directory.path}/db.json');
    await storage.save([lesson(day: 4), lesson(id: '2', day: 2)]);
    final handler = buildHandler(storage);

    expect(
      (await handler(Request('GET', Uri.parse('http://local/items'))))
          .statusCode,
      200,
    );
    expect(
      (await handler(Request('GET', Uri.parse('http://local/items?day=4'))))
          .statusCode,
      200,
    );
  });

  test('GET /items?day=x повертає 400', () async {
    final directory = await Directory.systemTemp.createTemp('lab4-invalid-day');
    addTearDown(() => directory.delete(recursive: true));
    final handler = buildHandler(Storage('${directory.path}/db.json'));

    final response = await handler(
      Request('GET', Uri.parse('http://local/items?day=x')),
    );

    expect(response.statusCode, 400);
  });

  test('GET /items/<id> повертає 200 або 404', () async {
    final directory = await Directory.systemTemp.createTemp('lab4-id');
    addTearDown(() => directory.delete(recursive: true));
    final storage = Storage('${directory.path}/db.json');
    await storage.save([lesson()]);
    final handler = buildHandler(storage);

    expect(
      (await handler(Request('GET', Uri.parse('http://local/items/1'))))
          .statusCode,
      200,
    );
    expect(
      (await handler(Request('GET', Uri.parse('http://local/items/99'))))
          .statusCode,
      404,
    );
  });

  test('POST /items повертає 201, 400 і 409 за правилами', () async {
    final directory = await Directory.systemTemp.createTemp('lab4-post');
    addTearDown(() => directory.delete(recursive: true));
    final storage = Storage('${directory.path}/db.json');
    final handler = buildHandler(storage);

    final created = await handler(
      Request(
        'POST',
        Uri.parse('http://local/items'),
        body: jsonEncode(lesson().toJson()),
        headers: {'content-type': 'application/json'},
      ),
    );
    expect(created.statusCode, 201);

    final invalid = await handler(
      Request('POST', Uri.parse('http://local/items'), body: '{'),
    );
    expect(invalid.statusCode, 400);

    final duplicate = await handler(
      Request(
        'POST',
        Uri.parse('http://local/items'),
        body: jsonEncode(lesson().toJson()),
        headers: {'content-type': 'application/json'},
      ),
    );
    expect(duplicate.statusCode, 409);
  });
}
