import 'dart:io';

import 'package:lab4/src/cli.dart';

Future<void> main(List<String> arguments) async {
  final exitCode = await run(arguments);
  if (exitCode != 0) {
    // ignore: avoid_print
    stderr.writeln('Код завершення: $exitCode');
  }
}
