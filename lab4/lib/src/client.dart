import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'lesson.dart';
import 'storage.dart';

class ClientException implements Exception {
  const ClientException(this.message);

  final String message;

  @override
  String toString() => 'ClientException: $message';
}

class HttpStatusException implements Exception {
  const HttpStatusException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'HttpStatusException: HTTP $statusCode';
}

Future<List<Lesson>> fetchLessons(http.Client client, Uri url) async {
  try {
    final response = await client.get(url).timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) {
      throw HttpStatusException(response.statusCode);
    }
    final Object? json = jsonDecode(utf8.decode(response.bodyBytes));
    return lessonsFromJson(json);
  } on TimeoutException {
    rethrow;
  } on http.ClientException catch (error) {
    throw ClientException(error.message);
  } on FormatException {
    rethrow;
  } on HttpStatusException {
    rethrow;
  }
}
