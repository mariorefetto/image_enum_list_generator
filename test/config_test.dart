import 'dart:io';

import 'package:image_enum_list_generator/image_enum_list_generator.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('image_enum'));
  tearDown(() => root.deleteSync(recursive: true));

  void write(String path, String content) =>
      File(p.join(root.path, path)).writeAsStringSync(content);

  Matcher throwsMessage(String message) => throwsA(
    isA<ImageEnumException>().having(
      (e) => e.message,
      'message',
      contains(message),
    ),
  );

  test('uses the default values without configuration', () {
    final config = Config.fromProject(root.path);
    expect(config.assetFolderPath, 'assets/images');
    expect(config.classFolderPath, 'lib/generated');
    expect(config.customClassName, 'ImageEnumList');
    expect(config.recursive, isTrue);
    expect(config.fileExtensions, contains('.webp'));
  });

  test('reads image_enum_list_generator.yaml', () {
    write('image_enum_list_generator.yaml', '''
asset_folder_path: images
class_folder_path: lib/src
custom_class_name: AppImages
recursive: false
file_extensions: [PNG, .webp]
''');
    final config = Config.fromProject(root.path);
    expect(config.assetFolderPath, 'images');
    expect(config.classFolderPath, 'lib/src');
    expect(config.customClassName, 'AppImages');
    expect(config.recursive, isFalse);
    expect(config.fileExtensions, {'.png', '.webp'});
  });

  test('reads the section of pubspec.yaml', () {
    write('pubspec.yaml', '''
name: app
image_enum_list_generator:
  custom_class_name: AppImages
''');
    expect(Config.fromProject(root.path).customClassName, 'AppImages');
  });

  test('accepts an empty file', () {
    write('image_enum_list_generator.yaml', '# nothing here');
    expect(Config.fromProject(root.path).customClassName, 'ImageEnumList');
  });

  test('explains what is wrong', () {
    write('image_enum_list_generator.yaml', 'recursive: maybe');
    expect(
      () => Config.fromProject(root.path),
      throwsMessage('`recursive: maybe`'),
    );
    expect(
      () => Config(customClassName: 'App Images'),
      throwsMessage('App Images'),
    );
  });
}
