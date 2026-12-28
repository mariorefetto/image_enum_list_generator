import 'dart:async';
import 'dart:io';

import 'package:image_enum_list_generator/src/config.dart';
import 'package:image_enum_list_generator/src/exception.dart';
import 'package:image_enum_list_generator/src/naming.dart';
import 'package:path/path.dart' as p;
import 'package:watcher/watcher.dart';
import 'package:yaml/yaml.dart';

/// Folders such as `2.0x`, which hold the high resolution variants of the
/// images next to them. Flutter picks the variant from the main image path.
final _variantFolder = RegExp(r'^@?\d+(\.\d+)?x$');

/// Generates a Dart enum from the images of a Flutter project.
class FlutterImageEnumList {
  /// Creates a generator for the project in [projectRoot].
  ///
  /// Messages are sent to [log], which prints them by default.
  FlutterImageEnumList({
    Config? config,
    this.projectRoot = '.',
    void Function(String message)? log,
  }) : config = config ?? Config(),
       _log = log ?? stdout.writeln;

  /// Creates a generator that uses the configuration found in [projectRoot].
  ///
  /// See [Config.fromProject] for where the configuration is read from.
  FlutterImageEnumList.fromProject({
    String projectRoot = '.',
    void Function(String message)? log,
  }) : this(
         config: Config.fromProject(projectRoot),
         projectRoot: projectRoot,
         log: log,
       );

  /// The settings in use.
  final Config config;

  /// The folder that contains the `pubspec.yaml` of the project.
  final String projectRoot;

  final void Function(String message) _log;

  /// The generated file.
  File get outputFile =>
      File(p.join(projectRoot, config.classFolderPath, 'image_enum_list.dart'));

  Directory get _assetFolder =>
      Directory(p.join(projectRoot, config.assetFolderPath));

  /// Writes the generated file, leaving it untouched if it is up to date.
  ///
  /// Returns the exit code of the command.
  int run() {
    final images = _findImages();
    _warnAboutUndeclaredFolders(images);

    final path = p.normalize(outputFile.path);
    if (_isUpToDate(images)) {
      _log('$path is up to date.');
    } else {
      outputFile
        ..createSync(recursive: true)
        ..writeAsStringSync(_generate(images));
      _log('Generated $path with ${images.length} image(s).');
    }
    return 0;
  }

  /// Verifies that the generated file is up to date, without writing it.
  ///
  /// Returns the exit code of the command: 0 if it is, 1 if it is not.
  int check() {
    final path = p.normalize(outputFile.path);
    if (_isUpToDate(_findImages())) {
      _log('$path is up to date.');
      return 0;
    }
    _log(
      '$path is not up to date. '
      'Run `dart run image_enum_list_generator` to update it.',
    );
    return 1;
  }

  /// Calls [run], then calls it again whenever an image changes.
  ///
  /// Completes only if the asset folder can no longer be watched.
  Future<int> watch() async {
    if (!_assetFolder.existsSync()) throw _missingFolder();

    void update() {
      try {
        run();
      } on ImageEnumException catch (e) {
        _log('Error: ${e.message}');
      }
    }

    final watcher = DirectoryWatcher(p.absolute(_assetFolder.path));
    Timer? debounce;
    final done = watcher.events.listen((event) {
      if (!_hasImageExtension(event.path)) return;
      // Copying a folder sends many events: wait for the last one.
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 200), update);
    }).asFuture<void>();

    await watcher.ready;
    update();
    _log('Watching ${config.assetFolderPath} (press Ctrl+C to stop)...');

    await done;
    debounce?.cancel();
    return 0;
  }

  /// The content of the generated file for the current images.
  String generate() => _generate(_findImages());

  bool _isUpToDate(List<String> images) =>
      outputFile.existsSync() &&
      // Git may check the file out with Windows line endings.
      outputFile.readAsStringSync().replaceAll('\r\n', '\n') ==
          _generate(images);

  /// The images to include, relative to the asset folder and sorted.
  List<String> _findImages() {
    if (!_assetFolder.existsSync()) throw _missingFolder();

    final images = [
      for (final entity in _assetFolder.listSync(
        recursive: config.recursive,
        followLinks: false,
      ))
        if (entity is File && _hasImageExtension(entity.path))
          p.split(p.relative(entity.path, from: _assetFolder.path)),
    ];
    final paths = [
      for (final parts in images)
        if (!parts.any((part) => part.startsWith('.')) &&
            !(parts.length > 1 &&
                _variantFolder.hasMatch(parts[parts.length - 2])))
          p.posix.joinAll(parts),
    ]..sort();

    if (paths.isEmpty) {
      throw ImageEnumException(
        'No images found in `${config.assetFolderPath}` with extension '
        '${config.fileExtensions.join(', ')}.',
      );
    }
    return paths;
  }

  bool _hasImageExtension(String path) =>
      config.fileExtensions.contains(p.extension(path).toLowerCase());

  ImageEnumException _missingFolder() => ImageEnumException(
    'The folder `${config.assetFolderPath}` does not exist. Create it or set '
    '`asset_folder_path` in `image_enum_list_generator.yaml`.',
  );

  String _generate(List<String> images) {
    final names = assignNames(images, typeName: config.customClassName);
    final values = [
      for (final image in images)
        '  /// `${_assetPath(image)}`\n'
            "  ${names[image]}('${_escape(_assetPath(image))}')",
    ];
    return '''
// GENERATED CODE - DO NOT MODIFY BY HAND
//
// To update it, run: dart run image_enum_list_generator
//
// dart format off
// ignore_for_file: type=lint

/// The images in `${_assetPath('')}`.
enum ${config.customClassName} {
${values.join(',\n\n')};

  const ${config.customClassName}(this.path);

  /// The asset path, to use for example with `Image.asset`.
  final String path;
}
''';
  }

  /// The path of [image] as Flutter expects it: relative to the project root
  /// and separated by `/` on every platform.
  String _assetPath(String image) {
    final folder = p.split(p.normalize(config.assetFolderPath));
    return p.posix.joinAll([...folder, image]);
  }

  String _escape(String path) =>
      path.replaceAllMapped(RegExp(r"[\\'$]"), (match) => '\\${match[0]}');

  /// Warns about the images that Flutter would not find at runtime because
  /// `pubspec.yaml` does not declare them.
  void _warnAboutUndeclaredFolders(List<String> images) {
    final pubspec = File(p.join(projectRoot, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return;

    final Object? content;
    try {
      content = loadYaml(pubspec.readAsStringSync());
    } on YamlException {
      return; // Pub reports it better than we could.
    }
    final flutter = content is YamlMap ? content['flutter'] : null;
    final assets = flutter is YamlMap ? flutter['assets'] : null;
    final declared = {
      if (assets is YamlList)
        for (final asset in assets) asset is YamlMap ? asset['path'] : asset,
    };

    final undeclared = {
      for (final path in images.map(_assetPath))
        if (!declared.contains(path) &&
            !declared.contains(Uri.encodeFull(path)) &&
            !declared.contains('${p.posix.dirname(path)}/'))
          '${p.posix.dirname(path)}/',
    };
    if (undeclared.isEmpty) return;
    _log(
      'Warning: some images are not declared in pubspec.yaml, so Flutter will '
      'not find them. Add under `flutter: assets:`\n'
      '${undeclared.map((folder) => '    - $folder').join('\n')}',
    );
  }
}
