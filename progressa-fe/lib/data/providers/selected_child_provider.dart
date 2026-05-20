import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/models/child_model.dart';
import 'package:progressa/core/storage/local_store.dart';
import 'dart:convert';

/// Provider to track the currently selected child for parent users
final selectedChildProvider =
    StateNotifierProvider<SelectedChildNotifier, ChildModel?>((ref) {
      return SelectedChildNotifier();
    });

class SelectedChildNotifier extends StateNotifier<ChildModel?> {
  static const String cacheKey = 'selected_child';

  SelectedChildNotifier() : super(null) {
    _loadFromCache();
  }

  void _loadFromCache() {
    final cachedData = LocalStore.getData(cacheKey);
    if (cachedData != null) {
      state = ChildModel.fromJson(jsonDecode(cachedData));
    }
  }

  @override
  set state(ChildModel? val) {
    super.state = val;
    if (val != null) {
      LocalStore.saveData(cacheKey, jsonEncode(val.toJson()));
    } else {
      LocalStore.clearData(cacheKey);
    }
  }
}
