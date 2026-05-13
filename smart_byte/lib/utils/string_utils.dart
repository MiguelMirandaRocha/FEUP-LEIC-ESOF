// lib/utils/string_utils.dart

/// Removes diacritics from a string, converting characters like 'á' to 'a'.
String removeDiacritics(String text) {
  const withDia =
      'ÀÁÂÃÄÅàáâãäåÒÓÔÕÕÖØòóôõöøÈÉÊËèéêëðÇçÐÌÍÎÏìíîïÙÚÛÜùúûüÑñŠšŸÿýŽž';
  const withoutDia =
      'AAAAAAaaaaaaOOOOOOOooooooEEEEeeeeeCcDIIIIiiiiUUUUuuuuNnSsYyyZz';

  String result = text;
  for (int i = 0; i < withDia.length; i++) {
    result = result.replaceAll(withDia[i], withoutDia[i]);
  }
  return result;
}

/// Normalizes text and splits it into individual lowercase alphanumeric tokens.
Set<String> normalizeAndTokenize(String text) {
  // Remove diacritics and convert to lowercase
  String normalized = removeDiacritics(text).toLowerCase();

  // Replace all non-alphanumeric characters with spaces
  normalized = normalized.replaceAll(RegExp(r'[^a-z0-9]'), ' ');

  // Split by whitespace, filter out empty strings, and return as a Set
  return normalized
      .split(RegExp(r'\s+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toSet();
}

/// Computes the Levenshtein distance between two strings to measure their similarity.
int levenshteinDistance(String s1, String s2) {
  if (s1.isEmpty) return s2.length;
  if (s2.isEmpty) return s1.length;

  List<int> v0 = List<int>.generate(s2.length + 1, (i) => i);
  List<int> v1 = List<int>.filled(s2.length + 1, 0);

  for (int i = 0; i < s1.length; i++) {
    v1[0] = i + 1;

    for (int j = 0; j < s2.length; j++) {
      int cost = (s1[i] == s2[j]) ? 0 : 1;
      int delete = v0[j + 1] + 1;
      int insert = v1[j] + 1;
      int match = v0[j] + cost;

      // Find the minimum of delete, insert, and match
      int minCost = delete < insert ? delete : insert;
      minCost = minCost < match ? minCost : match;

      v1[j + 1] = minCost;
    }

    for (int j = 0; j < v0.length; j++) {
      v0[j] = v1[j];
    }
  }

  return v1[s2.length];
}
