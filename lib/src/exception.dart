/// An error the user can fix, such as an invalid configuration.
class ImageEnumException implements Exception {
  const ImageEnumException(this.message);

  /// What went wrong and how to fix it.
  final String message;

  @override
  String toString() => 'ImageEnumException: $message';
}
