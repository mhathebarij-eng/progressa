import 'package:flutter_riverpod/flutter_riverpod.dart';
// ignore_for_file: avoid_print

import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/providers/selected_child_provider.dart';
import 'package:progressa/data/models/timetable_model.dart';
import 'package:progressa/core/storage/local_store.dart';
import 'package:progressa/data/models/school_class_model.dart';
import 'dart:convert';

final selectedTimetableClassIdProvider = StateProvider<int?>((ref) => null);

final timetableProvider = FutureProvider<List<TimetableModel>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final user = ref.watch(authStateProvider).value;
  final selectedChild = ref.watch(selectedChildProvider);
  final selectedClassId = ref.watch(selectedTimetableClassIdProvider);

  String path = '/timetables';
  String cacheKey = 'cached_timetables_global';

  if (user?.role == 'parent' && selectedChild != null) {
    path += '?student_id=${selectedChild.id}';
    cacheKey = 'cached_timetables_${selectedChild.id}';
  } else if (user?.role == 'teacher') {
    // Teachers see timetables only for their assigned classes
    // If they select a class (via selectedClassId), filter by that
    // Otherwise, fetch all timetables and filter client-side
    if (selectedClassId != null) {
      path += '?school_class_id=$selectedClassId';
      cacheKey = 'cached_timetables_teacher_class_$selectedClassId';
    } else {
      // Fetch all and filter client-side by teacher's assigned classes
      cacheKey = 'cached_timetables_teacher_${user?.id}';
    }
  } else if (user?.role == 'admin' && selectedClassId != null) {
    path += '?school_class_id=$selectedClassId';
    cacheKey = 'cached_timetables_class_$selectedClassId';
  }

  try {
    final response = await apiClient.dio.get(path);

    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      await LocalStore.saveData(cacheKey, jsonEncode(data));
      var results = data
          .map(
            (json) => TimetableModel.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();

      // Client-side filter for teachers: only show timetables for their assigned classes
      if (user?.role == 'teacher' && user?.classes != null) {
        final teacherClassIds = user!.classes
            .map((SchoolClassModel c) => c.id)
            .toSet();
        results = results
            .where((t) => teacherClassIds.contains(t.classId))
            .toList();
      }

      return results;
    }
  } catch (e, stackTrace) {
    print('Error loading timetable: $e');
    print(stackTrace);
    // Offline fallback
    final cachedData = await LocalStore.getData(cacheKey);
    if (cachedData != null) {
      try {
        final List<dynamic> data = jsonDecode(cachedData);
        var results = data
            .map(
              (json) =>
                  TimetableModel.fromJson(Map<String, dynamic>.from(json)),
            )
            .toList();

        // Client-side filter for teachers from cache as well
        if (user?.role == 'teacher' && user?.classes != null) {
          final teacherClassIds = user!.classes
              .map((SchoolClassModel c) => c.id)
              .toSet();
          results = results
              .where((t) => teacherClassIds.contains(t.classId))
              .toList();
        }

        return results;
      } catch (e) {
        print('Error parsing cached timetable: $e');
      }
    }
  }
  return [];
});
