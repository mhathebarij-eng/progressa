import 'package:hive_flutter/hive_flutter.dart';

class LocalStore {
  static const String dataBoxName = 'app_data_box';

  static const String apiCacheBoxName = 'api_cache';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(dataBoxName);
    await Hive.openBox(apiCacheBoxName);
  }

  static Future<void> saveCache(String key, dynamic value) async {
    final box = Hive.box(apiCacheBoxName);
    await box.put(key, value);
  }

  static dynamic getCache(String key) {
    final box = Hive.box(apiCacheBoxName);
    return box.get(key);
  }

  static Future<void> saveData(String key, dynamic value) async {
    final box = Hive.box(dataBoxName);
    await box.put(key, value);
  }

  static dynamic getData(String key) {
    final box = Hive.box(dataBoxName);
    return box.get(key);
  }

  static Future<void> clearData(String key) async {
    final box = Hive.box(dataBoxName);
    await box.delete(key);
  }

  static Future<void> clearAll() async {
    final box = Hive.box(dataBoxName);
    await box.clear();
  }
}
