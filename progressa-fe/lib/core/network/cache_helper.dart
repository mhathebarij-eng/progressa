import 'dart:convert';
import 'package:progressa/core/storage/local_store.dart';

abstract class CacheHelper {
  static Future<T> guardWithCache<T>({
    required String cacheKey,
    required Future<T> Function() fetch,
    required T Function(dynamic) fromJson,
    required dynamic Function(T) toJson,
  }) async {
    try {
      final result = await fetch();
      await LocalStore.saveData(cacheKey, jsonEncode(toJson(result)));
      return result;
    } catch (e) {
      final cachedData = LocalStore.getData(cacheKey);
      if (cachedData != null) {
        return fromJson(jsonDecode(cachedData));
      }
      rethrow;
    }
  }
}
