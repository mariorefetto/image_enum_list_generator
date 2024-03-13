import 'dart:io';

import 'package:yaml/yaml.dart';

/// A class containing default configuration values.
///
/// This class provides default values for asset folder path, class folder path,
/// file extensions, custom class name, and recursive flag.
class DefaultConfig {
  static const String assetFolderPath = 'assets/images';
  static const String classFolderPath = 'lib/generated';

  static const List<String> fileExtensions = [
    '.jpg',
    '.png',
    '.svg',
  ];

  static const bool recursive = true;

  static const String customClassName = 'ImageEnumList';
}

/// A class representing the configuration settings.
///
/// This class stores configuration settings for the image enum list generator,
/// including asset folder path, class folder path, file extensions, custom class name,
/// and recursive flag.
class Config {
  late String assetFolderPath;
  late String classFolderPath;
  late List<String> fileExtensions;
  late String customClassName;
  late bool recursive;

  /// Constructs a [Config] instance with default values.
  Config({
    this.assetFolderPath = DefaultConfig.assetFolderPath,
    this.classFolderPath = DefaultConfig.classFolderPath,
    this.fileExtensions = DefaultConfig.fileExtensions,
    this.customClassName = DefaultConfig.customClassName,
    this.recursive = DefaultConfig.recursive,
  });

  /// Constructs a [Config] instance by loading values from a YAML file.
  ///
  /// The [filePath] parameter specifies the path to the YAML configuration file.
  Config.fromFile(String filePath) {
    String yamlContent = File(filePath).readAsStringSync();
    YamlMap yamlMap = loadYaml(yamlContent);
    assetFolderPath =
        yamlMap['asset_folder_path'] ?? DefaultConfig.assetFolderPath;
    classFolderPath =
        yamlMap['class_folder_path'] ?? DefaultConfig.classFolderPath;
    customClassName =
        yamlMap['custom_class_name'] ?? DefaultConfig.customClassName;
    recursive = yamlMap['recursive'] ?? DefaultConfig.recursive;
    if (yamlMap['file_extensions'] is YamlList) {
      fileExtensions = _getListFromYamlList(yamlMap['file_extensions']);
    } else {
      fileExtensions = DefaultConfig.fileExtensions;
    }
  }

  /// Converts a [YamlList] to a list of strings.
  ///
  /// The [yamlList] parameter is the YAML list to be converted.
  List<String> _getListFromYamlList(YamlList yamlList) {
    List<String> list = [];
    list.addAll(yamlList.map((el) => el.toString()).toList());
    return list;
  }
}
