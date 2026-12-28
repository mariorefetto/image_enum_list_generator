import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('image_enum'));
  tearDown(() => root.deleteSync(recursive: true));

  void addImage() =>
      File(p.join(root.path, 'assets/images/logo.png'))
          .createSync(recursive: true);

  Future<ProcessResult> run(
    List<String> args, {
    String script = 'image_enum_list_generator.dart',
  }) => Process.run(Platform.resolvedExecutable, [
    p.absolute('bin', script),
    ...args,
  ], workingDirectory: root.path);

  test('reports the errors', () async {
    final [missing, unknown, help] = await Future.wait([
      run([]),
      run(['nope']),
      run(['--help']),
    ]);
    expect(missing.exitCode, 1);
    expect(missing.stderr, contains('`assets/images` does not exist'));
    expect(unknown.exitCode, 2);
    expect(help.exitCode, 0);
    expect(help.stdout, contains('watch'));
  });

  test('generates and checks the file', () async {
    addImage();
    expect((await run(['check'])).exitCode, 1);
    // The old entry point must keep working.
    expect((await run(['run'], script: 'main.dart')).exitCode, 0);
    expect((await run(['check'])).exitCode, 0);
  });
}
