import 'package:flutter_riverpod/flutter_riverpod.dart';
// ignore_for_file: avoid_print

import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/providers/selected_child_provider.dart';
import 'package:progressa/data/models/exam_model.dart';
import 'package:progressa/core/storage/local_store.dart';
import 'dart:convert';

final selectedExamClassIdProvider = StateProvider<int?>((ref) => null);

final examsProvider = FutureProvider<List<ExamModel>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final user = ref.watch(authStateProvider).value;
  final selectedChild = ref.watch(selectedChildProvider);
  final selectedClassId = ref.watch(selectedExamClassIdProvider);

  String path = '/exams';
  String cacheKey = 'cached_exams_global';

  if (user?.role == 'parent' && selectedChild != null) {
    path += '?student_id=${selectedChild.id}';
    cacheKey = 'cached_exams_${selectedChild.id}';
  } else if (user?.role == 'admin' && selectedClassId != null) {
    path += '?school_class_id=$selectedClassId';
    cacheKey = 'cached_exams_class_$selectedClassId';
  }

  try {
    final response = await apiClient.dio.get(path);

    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      await LocalStore.saveData(cacheKey, jsonEncode(data));
      return data
          .map((json) => ExamModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    }
  } catch (e, stackTrace) {
    print('Error loading exams: $e');
    print(stackTrace);
    // Offline fallback
    final cachedData = await LocalStore.getData(cacheKey); // Fixed await
    if (cachedData != null) {
      try {
        final List<dynamic> data = jsonDecode(cachedData);
        return data
            .map((json) => ExamModel.fromJson(Map<String, dynamic>.from(json)))
            .toList();
      } catch (e) {
        print('Error parsing cached exams: $e');
      }
    }
  }
  return [];
});
