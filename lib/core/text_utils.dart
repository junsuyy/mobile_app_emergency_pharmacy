/// Encapsulation: normalizes queries and medicine labels for case- and punctuation-insensitive matching.
class TextUtils {
  const TextUtils._();

  static final RegExp _nonAlnum = RegExp(r'[^a-z0-9\s]');
  static final RegExp _multiSpace = RegExp(r'\s+');

  static String normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll(_nonAlnum, ' ')
        .replaceAll(_multiSpace, ' ')
        .trim();
  }
}
