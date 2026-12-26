import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

import 'client.dart';
import 'server.dart';
import 'storage.dart';

String defaultDataPath() =>
    path.join(Directory.current.path, 'data', 'db.json');

Future<int> run(List<String> arguments) async {
  if (arguments.isEmpty ||
      arguments.first == 'help' ||
      arguments.first == '-h') {
    printHelp();
    return 0;
  }

  try {
    switch (arguments.first) {
      case 'fetch':
        await runFetch(arguments.skip(1).toList());
      case 'serve':
        await runServe(arguments.skip(1).toList());
      case 'process':
        await runProcess(arguments.skip(1).toList());
      case _:
        stderr.writeln('Невідома команда: ${arguments.first}');
        printHelp();
        return 64;
    }
    return 0;
  } on ClientException catch (error) {
    stderr.writeln(error);
    return 69;
  } on HttpStatusException catch (error) {
    stderr.writeln(error);
    return 76;
  } on FormatException catch (error) {
    stderr.writeln('Некоректні дані: ${error.message}');
    return 65;
  } on TimeoutException catch (error) {
    stderr.writeln('TimeoutException: $error');
    return 75;
  } on SocketException catch (error) {
    stderr.writeln('ClientException: $error');
    return 69;
  } catch (error) {
    stderr.writeln(error);
    return 1;
  }
}

Future<void> runFetch(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption('url', defaultsTo: 'http://127.0.0.1:8080/items')
    ..addOption('save', defaultsTo: defaultDataPath())
    ..addOption('day');
  final options = parser.parse(arguments);
  final uri = Uri.parse(options['url'] as String);
  final dayText = options['day'] as String?;
  final Uri requestUri = dayText == null
      ? uri
      : uri.replace(queryParameters: {'day': dayText});

  final client = http.Client();
  try {
    final lessons = await fetchLessons(client, requestUri);
    await Storage(options['save'] as String).save(lessons);
    print(jsonEncode([for (final lesson in lessons) lesson.toJson()]));
  } finally {
    client.close();
  }
}

Future<void> runServe(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption('host', defaultsTo: '127.0.0.1')
    ..addOption('port', defaultsTo: '8080')
    ..addOption('file', defaultsTo: defaultDataPath());
  final options = parser.parse(arguments);
  final host = options['host'] as String;
  final port = int.tryParse(options['port'] as String);
  if (port == null || port < 1 || port > 65535) {
    throw FormatException('Некоректний порт: ${options['port']}');
  }

  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addHandler(buildHandler(Storage(options['file'] as String)));
  final server = await shelf_io.serve(handler, host, port);
  print('HTTP-сервіс: http://$host:${server.port}');
  print('Натисніть Ctrl+C для зупинки');
  await Completer<void>().future;
}

Future<void> runProcess(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption('file', defaultsTo: defaultDataPath())
    ..addOption('day');
  final options = parser.parse(arguments);
  final lessons = await Storage(options['file'] as String).load();
  final dayText = options['day'] as String?;
  if (dayText != null && int.tryParse(dayText) == null) {
    throw const FormatException('day має бути числом');
  }
  final day = dayText == null ? null : int.parse(dayText);
  final selected = [
    for (final lesson in lessons)
      if (day == null || lesson.day == day) lesson,
  ];
  print(jsonEncode([for (final lesson in selected) lesson.toJson()]));
}

void printHelp() {
  print('''Команди:
  dart run bin/lab4.dart fetch --url=<URL> --save=<шлях> [--day=<день>]
  dart run bin/lab4.dart serve --host=127.0.0.1 --port=8080 --file=<шлях>
  dart run bin/lab4.dart process --file=<шлях> [--day=<день>]
  dart run bin/lab4.dart help
''');
}
