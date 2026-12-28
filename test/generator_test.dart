import 'dart:async';
import 'dart:io';

import 'package:image_enum_list_generator/image_enum_list_generator.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory root;
  late List<String> logs;

  setUp(() {
    root = Directory.systemTemp.createTempSync('image_enum');
    logs = [];
  });
  tearDown(() => root.deleteSync(recursive: true));

  void addImages(List<String> paths) {
    for (final path in paths) {
      File(p.join(root.path, 'assets/images', path))
          .createSync(recursive: true);
    }
  }

  FlutterImageEnumList generator([Config? config]) => FlutterImageEnumList(
    config: config,
    projectRoot: root.path,
    log: logs.add,
  );

  test('generates an enum with the full asset paths', () {
    addImages(['logo.png', 'icons/home.svg', 'notes.txt', '.hidden.png']);
    expect(generator(Config(customClassName: 'AppImages')).generate(), '''
// GENERATED CODE - DO NOT MODIFY BY HAND
//
// To update it, run: dart run image_enum_list_generator
//
// dart format off
// ignore_for_file: type=lint

/// The images in `assets/images`.
enum AppImages {
  /// `assets/images/icons/home.svg`
  home('assets/images/icons/home.svg'),

  /// `assets/images/logo.png`
  logo('assets/images/logo.png');

  const AppImages(this.path);

  /// The asset path, to use for example with `Image.asset`.
  final String path;
}
''');
  });

  test('skips the resolution variants', () {
    addImages(['logo.png', '2.0x/logo.png', '3x/logo.png', '@2x/logo.png']);
    expect("logo('".allMatches(generator().generate()), hasLength(1));
  });

  test('skips subfolders when not recursive', () {
    addImages(['logo.png', 'icons/home.png']);
    expect(
      generator(Config(recursive: false)).generate(),
      isNot(contains('home')),
    );
  });

  test('ignores the case of the extension', () {
    addImages(['photo.JPG']);
    expect(generator().generate(), contains('assets/images/photo.JPG'));
  });

  test('generates code without errors for difficult file names', () async {
    addImages([
      '404.png', 'class.png', 'index.png', "it's \$5.png", 'logo.png', //
      'logo.svg', 'home/icon.png', 'user/icon.png', 'a-b.png', 'a_b.png',
      'imageEnumList.png', 'città.png',
    ]);
    generator().run();
    final result = await Process.run(Platform.resolvedExecutable, [
      'analyze',
      root.path,
    ]);
    expect(result.exitCode, 0, reason: '${result.stdout}');
  });

  test('fails when there is nothing to generate', () {
    expect(() => generator().run(), throwsA(isA<ImageEnumException>()));
    addImages(['notes.txt']);
    expect(() => generator().run(), throwsA(isA<ImageEnumException>()));
  });

  test('writes only when something changed', () {
    addImages(['logo.png']);
    final file = (generator()..run()).outputFile;
    final old = DateTime(2020);
    file.setLastModifiedSync(old);

    generator().run();
    expect(file.lastModifiedSync(), old);

    addImages(['photo.png']);
    generator().run();
    expect(file.readAsStringSync(), contains('photo.png'));
  });

  test('check detects an outdated file without writing it', () {
    addImages(['logo.png']);
    expect(generator().check(), 1);
    expect(generator().outputFile.existsSync(), isFalse);

    generator().run();
    expect(generator().check(), 0);

    addImages(['photo.png']);
    expect(generator().check(), 1);
  });

  test('warns about the images missing from pubspec.yaml', () {
    addImages(['logo.png', 'icons/home.png', 'flags/it.png']);
    File(p.join(root.path, 'pubspec.yaml')).writeAsStringSync('''
name: app
flutter:
  assets:
    - assets/images/
    - path: assets/images/flags/
''');
    generator().run();
    expect(logs.first, contains('- assets/images/icons/'));
    expect(logs.first, isNot(contains('flags')));
    expect(logs.first, isNot(contains('- assets/images/\n')));
  });

  test('watch updates the file when an image is added', () async {
    addImages(['logo.png']);
    final watching = Completer<void>();
    final updated = Completer<void>();
    final watched = FlutterImageEnumList(
      projectRoot: root.path,
      log: (message) {
        if (message.startsWith('Watching')) watching.complete();
        if (message.contains('2 image(s)')) updated.complete();
      },
    );
    unawaited(watched.watch());
    await watching.future;

    addImages(['photo.png']);
    await updated.future.timeout(const Duration(seconds: 10));
    expect(watched.outputFile.readAsStringSync(), contains('photo.png'));
  });
}
