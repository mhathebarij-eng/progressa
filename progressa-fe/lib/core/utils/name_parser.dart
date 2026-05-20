class NameParser {
  /// Parses a name from various formats (String, Map with first/last, Legacy name)
  /// Returns a String (if simple) or a `Map<String, String>` (if localized)
  static dynamic parse(dynamic data) {
    if (data == null) return '';
    if (data is String) return data;

    if (data is Map) {
      // 1. Try 'name' (legacy/simple) - ONLY if it's a string.
      // If 'name' is a Map, it might be a localized string, which is fine to return.
      if (data['name'] != null) return data['name'];

      // 2. Try first_name / last_name
      final firstName = data['first_name'];
      final lastName = data['last_name'];

      // If either is a Map, we have localization (backend translatable)
      if (firstName is Map || lastName is Map) {
        final Map<String, String> combined = {};
        // Cast to Map<String, dynamic> to be safe, then convert values to String
        final fnMap = firstName is Map
            ? Map<String, dynamic>.from(firstName)
            : {'en': firstName};
        final lnMap = lastName is Map
            ? Map<String, dynamic>.from(lastName)
            : {'en': lastName};

        // Collect all language keys
        final allKeys = {...fnMap.keys, ...lnMap.keys};

        for (final key in allKeys) {
          final f =
              fnMap[key]?.toString() ??
              fnMap.values.firstOrNull?.toString() ??
              '';
          final l =
              lnMap[key]?.toString() ??
              lnMap.values.firstOrNull?.toString() ??
              '';
          combined[key] = '$f $l'.trim();
        }
        return combined;
      }

      // If both are primitives (or null)
      final f = firstName?.toString() ?? '';
      final l = lastName?.toString() ?? '';
      return '$f $l'.trim();
    }

    return '';
  }
}
