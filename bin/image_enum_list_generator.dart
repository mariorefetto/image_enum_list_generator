import 'dart:io';

import 'package:image_enum_list_generator/image_enum_list_generator.dart';

const _usage = '''
Generates a type-safe Dart enum from your image assets.

Usage: dart run image_enum_list_generator [command]

Commands:
  run      Generate the enum once (default).
  watch    Generate the enum, then again whenever an image changes.
  check    Exit with code 1 if the generated file is not up to date.
  help     Show this message.''';

Future<void> main(List<String> args) async {
  final command = args.isEmpty ? 'run' : args.first;

  if (const {'help', '--help', '-h'}.contains(command)) {
    stdout.writeln(_usage);
    return;
  }

  try {
    final generator = FlutterImageEnumList.fromProject();
    switch (command) {
      case 'run':
        exitCode = generator.run();
      case 'watch':
        exitCode = await generator.watch();
      case 'check':
        exitCode = generator.check();
      default:
        stderr.writeln('`$command` is not a valid command.\n\n$_usage');
        exitCode = 2;
    }
  } on ImageEnumException catch (e) {
    stderr.writeln('Error: ${e.message}');
    exitCode = 1;
  }
}
