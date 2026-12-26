import 'dart:async';
import 'dart:io';

import 'package:args/args.dart';
import 'package:http/http.dart' as http;
import 'package:shelf/shelf_io.dart' as io;

import 'client.dart';
import 'server.dart';
import 'storage.dart';

const _usageError = 64;

/// Описує команди fetch, serve і process.
ArgParser buildParser() => ArgParser()
  ..addFlag('help', abbr: 'h', negatable: false, help: 'Довідка')
  ..addCommand(
    'fetch',
    ArgParser()..addOption('url', help: 'Адреса JSON-масиву занять'),
  )
  ..addCommand('serve', ArgParser()..addOption('port', defaultsTo: '8080'))
  ..addCommand('process', ArgParser()..addOption('file', help: 'Шлях'));

/// Виконує команду; помилки пише в stderr і задає [exitCode].
Future<void> run(List<String> arguments) async {
  final parser = buildParser();
  void usage(String message) {
    stderr.writeln(
      '$message\nКоманди: fetch --url, serve --port, '
      'process --file\n${parser.usage}',
    );
    exitCode = _usageError;
  }

  try {
    final args = parser.parse(arguments);
    final command = args.command;
    if (args.flag('help')) {
      print(
        'Команди: fetch --url, serve --port, process --file\n'
        '${parser.usage}',
      );
      return;
    }
    switch (command?.name) {
      case 'fetch':
        final url = Uri.tryParse(command?.option('url') ?? '');
        if (url == null || !url.hasScheme) return usage('Вкажіть --url');
        final client = http.Client();
        try {
          final lessons = await fetchLessons(client, url);
          await Storage(defaultDbPath).save(lessons);
          print('Збережено занять: ${lessons.length}');
        } finally {
          client.close();
        }
      case 'serve':
        final port = int.tryParse(command?.option('port') ?? '');
        if (port == null) return usage('Некоректний порт');
        await io.serve(buildHandler(Storage(defaultDbPath)), 'localhost', port);
        print('Сервер: http://localhost:$port');
      case 'process':
        final file = command?.option('file');
        if (file == null) return usage('Вкажіть --file');
        print('Рядків: ${await countLines(file)}');
      default:
        usage('Вкажіть команду');
    }
  } on FormatException catch (e) {
    stderr.writeln('Некоректні дані: ${e.message}');
    exitCode = 65;
  } on http.ClientException catch (e) {
    stderr.writeln('Немає з’єднання: ${e.message}');
    exitCode = 69;
  } on TimeoutException {
    stderr.writeln('Сервер не відповів вчасно');
    exitCode = 75;
  } on HttpStatusException catch (e) {
    stderr.writeln(e);
    exitCode = 76;
  } on FileSystemException catch (e) {
    stderr.writeln('Помилка файлу: ${e.message}');
    exitCode = 74;
  }
}
