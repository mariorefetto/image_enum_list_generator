import 'package:path/path.dart' as p;

final _word = RegExp('[A-Z]+(?![a-z])[0-9]*|[A-Z]?[a-z][a-z0-9]*|[0-9]+[a-z]*');

/// Words that cannot name an enum value, either because the language reserves
/// them or because they clash with a member of the generated enum.
const _reserved = {
  // Reserved words.
  'assert', 'await', 'break', 'case', 'catch', 'class', 'const', 'continue',
  'default', 'do', 'else', 'enum', 'extends', 'false', 'final', 'finally',
  'for', 'if', 'in', 'is', 'new', 'null', 'rethrow', 'return', 'super',
  'switch', 'this', 'throw', 'true', 'try', 'var', 'void', 'while', 'with',
  'yield',
  // Enum members.
  'hashCode', 'index', 'name', 'noSuchMethod', 'path', 'runtimeType',
  'toString', 'values',
};

/// Whether [name] can be used as the name of a Dart type.
bool isValidTypeName(String name) =>
    RegExp(r'^[A-Za-z_$][A-Za-z0-9_$]*$').hasMatch(name) &&
    !_reserved.contains(name);

/// Converts [input] to a camel case identifier, treating every character that
/// is not an ASCII letter or digit as a separator.
String toCamelCase(String input) {
  final words = _word.allMatches(input).map((m) => m[0]!.toLowerCase());
  if (words.isEmpty) return '';
  return words.first + words.skip(1).map(_capitalize).join();
}

String _capitalize(String word) => word[0].toUpperCase() + word.substring(1);

/// Assigns a unique enum value name to each of [paths].
///
/// The paths use `/` and are relative to the asset folder. Names come from the
/// file name; when several files share it, the folder, then the extension, then
/// both are added to all of them. [typeName] is the name of the enum, which
/// none of its values can use.
Map<String, String> assignNames(List<String> paths, {String typeName = ''}) {
  final groups = <String, List<String>>{};
  for (final path in paths) {
    (groups[_identifier([_baseName(path)], typeName)] ??= []).add(path);
  }

  final names = <String, String>{};
  final used = <String>{
    // Files with a name of their own keep it, whatever the others become.
    for (final MapEntry(:key, :value) in groups.entries)
      if (value.length == 1) key,
  };
  for (final MapEntry(key: name, value: group) in groups.entries) {
    if (group.length == 1) {
      names[group.single] = name;
      continue;
    }
    final candidates = _disambiguate(group, typeName);
    for (final (i, path) in group.indexed) {
      var unique = candidates[i];
      for (var n = 2; !used.add(unique); n++) {
        unique = '${candidates[i]}$n';
      }
      names[path] = unique;
    }
  }
  return names;
}

List<String> _disambiguate(List<String> group, String typeName) {
  List<String> build(List<String> Function(String path) parts) => [
    for (final path in group) _identifier(parts(path), typeName),
  ];

  String folder(String path) => p.posix.dirname(path);
  String extension(String path) => p.posix.extension(path);

  final options = [
    build((path) => [folder(path), _baseName(path)]),
    build((path) => [_baseName(path), extension(path)]),
    build((path) => [folder(path), _baseName(path), extension(path)]),
  ];
  return options.firstWhere(
    (names) => names.toSet().length == names.length,
    orElse: () => options.last,
  );
}

String _baseName(String path) => p.posix.basenameWithoutExtension(path);

String _identifier(List<String> parts, String typeName) {
  final name = toCamelCase(parts.join('/'));
  if (name.isEmpty) return 'image';
  if (name.startsWith(RegExp('[0-9]'))) return 'image$name';
  if (_reserved.contains(name) || name == typeName) return '${name}Image';
  return name;
}
