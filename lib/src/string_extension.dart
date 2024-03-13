extension StringCasingExtension on String {
  /// Converts the first character of the string to uppercase and the rest to lowercase.
  ///
  /// Returns the string with the first character capitalized.
  String toCapitalized() =>
      length > 0 ? '${this[0].toUpperCase()}${substring(1).toLowerCase()}' : '';

  /// Converts each word in the string to title case.
  ///
  /// Returns the string with each word capitalized.
  String toTitleCase() => replaceAll(RegExp(' +'), ' ')
      .split(' ')
      .map((str) => str.toCapitalized())
      .join(' ');

  /// Converts the string to camel case.
  ///
  /// Returns the string in camel case format.
  String get toCamelCase {
    List<String> words = split(RegExp(r'[_-]'));
    String camelCase = words.first.toLowerCase();
    for (int i = 1; i < words.length; i++) {
      camelCase += words[i].capitalize;
    }
    return camelCase;
  }

  /// Capitalizes the first character of the string.
  ///
  /// Returns the string with the first character capitalized.
  String get capitalize =>
      isNotEmpty ? '${this[0].toUpperCase()}${substring(1)}' : this;
}
