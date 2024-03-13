/// A library for generating enum-like classes from image assets.
///
/// This library provides functionality for organizing image files into
/// Dart enum-like classes based on the specified configuration.
library image_enum_list_generator;

import 'dart:core';
import 'dart:io';

import 'package:image_enum_list_generator/src/string_extension.dart';
import 'package:path/path.dart' as p;
import 'package:watcher/watcher.dart';

import 'src/config.dart';

/// A class for generating enum-like classes from image assets.
///
/// The [FlutterImageEnumList] class provides methods for organizing image
/// files into Dart enum-like classes based on the specified configuration.
class FlutterImageEnumList {
  late Config config;

  /// Constructs a [FlutterImageEnumList] instance with default configuration.
  FlutterImageEnumList() {
    config = Config();
  }

  /// Constructs a [FlutterImageEnumList] instance with the specified configuration.
  ///
  /// [assetFolderPath], [classFolderPath], [customClassName], [fileExtensions], and [recursive]
  /// are optional parameters to customize the configuration.
  FlutterImageEnumList.withConfig({
    String assetFolderPath = DefaultConfig.assetFolderPath,
    String classFolderPath = DefaultConfig.classFolderPath,
    String customClassName = DefaultConfig.customClassName,
    List<String> fileExtensions = DefaultConfig.fileExtensions,
    bool recursive = DefaultConfig.recursive,
  }) {
    config = Config(
      assetFolderPath: assetFolderPath,
      classFolderPath: classFolderPath,
      customClassName: customClassName,
      fileExtensions: fileExtensions,
      recursive: recursive,
    );
  }

  /// Constructs a [FlutterImageEnumList] instance with configuration loaded from a file.
  ///
  /// The [configPath] parameter specifies the path to the configuration file.
  FlutterImageEnumList.withConfigFile(String configPath) {
    config = Config.fromFile(configPath);
  }

  /// [For CLI] Organizes image files according to the settings in the configuration.
  ///
  /// Returns the exit code of the operation.
  Future<int> run() async {
    int exitCode = 0;

    final List<FileSystemEntity> entities = _getFileEntitiesInDirectory(
        config.assetFolderPath, config.fileExtensions, config.recursive);

    await writeListToFile(entities);

    return exitCode;
  }

  /// [For CLI] Watches and organizes image files based on the settings in the configuration.
  ///
  /// Returns the exit code of the operation.
  Future<int> watch() async {
    const int exitCode = 0;

    run();
    print('Watching...');

    final watcher = DirectoryWatcher(p.absolute(config.assetFolderPath));
    await for (var event in watcher.events) {
      if (event.type == ChangeType.ADD ||
          event.type == ChangeType.MODIFY ||
          event.type == ChangeType.REMOVE) {
        final f = File(event.path);
        print(f.toString());
        if (_matchWithFileExtensions(f)) {
          run();
        }
      }
    }

    return exitCode;
  }

  /// Writes the enum-like class to a file.
  ///
  /// [entities] is a list of image file entities to be processed.
  Future<void> writeListToFile(List<FileSystemEntity> entities) async {
    String generatedFilePath = config.classFolderPath;
    Directory current = Directory.current;
    String fullDirectoryPath = '${current.path}/$generatedFilePath';

    await Directory(fullDirectoryPath).create(recursive: true);

    String fullFilePath = '$fullDirectoryPath/image_enum_list.dart';

    File file = await File(fullFilePath).create(recursive: true);
    String content = "class ${config.customClassName} {\n";
    content += "  ${config.customClassName}._();\n";
    entities.sort((a, b) => a.toString().compareTo(b.toString()));

    for (var entity in entities) {
      final String assetName = p.basenameWithoutExtension(entity.path);
      final String camelCaseAssetName = assetName.toCamelCase;
      final String asset =
          "  static String get $camelCaseAssetName => '$assetName';\n";
      content += asset;
    }

    content += "}";
    await file.writeAsString(content);

    print('File image_enum_list_generator.dart successfully created.');
  }

  /// Returns a list of all image files in the specified directory filtered by file extensions.
  ///
  /// [directoryPath] is the path to the directory containing the image files.
  /// [fileExtensions] is a list of file extensions to filter the image files.
  /// [recursive] indicates whether to search the directory recursively.
  List<FileSystemEntity> _getFileEntitiesInDirectory(
      String directoryPath, List<String> fileExtensions, bool recursive) {
    var dir = Directory(directoryPath);
    var entities = <FileSystemEntity>[];
    entities = dir
        .listSync(recursive: recursive, followLinks: false)
        .where((entity) => entity is File && _matchWithFileExtensions(entity))
        .toList();

    return entities;
  }

  /// Returns true if the file should be organized based on its extension.
  ///
  /// [file] is the file to be checked against the configuration.
  bool _matchWithFileExtensions(File file) {
    var fileExtensionsSet = Set.from(config.fileExtensions);
    return fileExtensionsSet.contains(p.extension(file.path));
  }

  /// Converts a string to camel case.
  ///
  /// [input] is the string to be converted.
  String toCamelCase(String input) {
    return input.split('_').map((word) {
      if (word.isEmpty) {
        return '';
      }
      return word[0].toUpperCase() + word.substring(1);
    }).join('');
  }
}
