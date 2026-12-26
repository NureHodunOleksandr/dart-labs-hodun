import 'dart:convert';

import 'package:http/http.dart' as http;

import 'lesson.dart';

const _timeout = Duration(seconds: 10);

/// Завантажує заняття з [url] через переданий [client].
///
/// Кидає [http.ClientException] без з'єднання, [HttpStatusException] для
/// статусу, відмінного від 200, і [FormatException] для некоректного тіла.
Future<List<Lesson>> fetchLessons(http.Client client, Uri url) async {
  final response = await client.get(url).timeout(_timeout);
  if (response.statusCode != 200) {
    throw HttpStatusException(response.statusCode);
  }
  return lessonsFromJson(jsonDecode(utf8.decode(response.bodyBytes)));
}

/// Неуспішний статус HTTP.
class HttpStatusException implements Exception {
  /// Створює виняток для [status].
  const HttpStatusException(this.status);

  /// Код відповіді.
  final int status;

  @override
  String toString() => 'Сервер відповів статусом $status';
}
