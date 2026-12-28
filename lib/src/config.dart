import 'dart:io';

import 'package:image_enum_list_generator/src/exception.dart';
import 'package:image_enum_list_generator/src/naming.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// The values used for the settings that are not configured.
abstract final class DefaultConfig {
  static const String assetFolderPath = 'assets/images';
  static const String classFolderPath = 'lib/generated';
  static const String customClassName = 'ImageEnumList';
  static const bool recursive = true;
  static const List<String> fileExtensions = [
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.gif',
    '.svg',
  ];
}

/// The settings of the generator.
class Config {
  /// Creates a configuration, using [DefaultConfig] for the omitted values.
  ///
  /// Throws an [ImageEnumException] if [customClassName] is not a valid name
  /// for a Dart type.
  Config({
    this.assetFolderPath = DefaultConfig.assetFolderPath,
    this.classFolderPath = DefaultConfig.classFolderPath,
    this.customClassName = DefaultConfig.customClassName,
    this.recursive = DefaultConfig.recursive,
    List<String> fileExtensions = DefaultConfig.fileExtensions,
  }) : fileExtensions = {
         for (final extension in fileExtensions)
           extension.startsWith('.')
               ? extension.toLowerCase()
               : '.${extension.toLowerCase()}',
       } {
    if (!isValidTypeName(customClassName)) {
      throw ImageEnumException(
        '`custom_class_name: $customClassName` is not a valid Dart type name.',
      );
    }
  }

  /// Loads the configuration of the project in [projectRoot].
  ///
  /// Reads `image_enum_list_generator.yaml` or, if there is no such file, the
  /// `image_enum_list_generator` section of `pubspec.yaml`. Falls back to the
  /// default values when neither exists.
  factory Config.fromProject([String projectRoot = '.']) {
    final configFile = File(p.join(projectRoot, '$_name.yaml'));
    if (configFile.existsSync()) return Config.fromFile(configFile.path);

    final pubspec = File(p.join(projectRoot, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return Config();
    final content = _readYaml(pubspec);
    return Config._fromYaml(content is YamlMap ? content[_name] : null);
  }

  /// Loads the configuration from the YAML file at [filePath].
  factory Config.fromFile(String filePath) =>
      Config._fromYaml(_readYaml(File(filePath)));

  factory Config._fromYaml(Object? yaml) {
    if (yaml == null) return Config();
    if (yaml is! YamlMap) {
      throw const ImageEnumException(
        'The configuration must be a map of settings.',
      );
    }

    T read<T>(String key, T defaultValue) {
      final value = yaml[key];
      if (value == null) return defaultValue;
      if (value is T) return value;
      throw ImageEnumException('`$key: $value` is not valid.');
    }

    return Config(
      assetFolderPath: read('asset_folder_path', DefaultConfig.assetFolderPath),
      classFolderPath: read('class_folder_path', DefaultConfig.classFolderPath),
      customClassName: read('custom_class_name', DefaultConfig.customClassName),
      recursive: read('recursive', DefaultConfig.recursive),
      fileExtensions: [
        for (final extension in read<List<Object?>>(
          'file_extensions',
          DefaultConfig.fileExtensions,
        ))
          '$extension',
      ],
    );
  }

  static const _name = 'image_enum_list_generator';

  /// The folder that contains the images, relative to the project root.
  final String assetFolderPath;

  /// The folder of the generated file, relative to the project root.
  final String classFolderPath;

  /// The name of the generated enum.
  final String customClassName;

  /// Whether to include the images in the subfolders of [assetFolderPath].
  final bool recursive;

  /// The extensions to include, in lower case and with the leading dot.
  final Set<String> fileExtensions;
}

Object? _readYaml(File file) {
  try {
    return loadYaml(file.readAsStringSync());
  } on FileSystemException catch (e) {
    throw ImageEnumException('Cannot read `${file.path}`: ${e.message}.');
  } on YamlException catch (e) {
    throw ImageEnumException('`${file.path}` is not valid YAML: ${e.message}');
  }
}
