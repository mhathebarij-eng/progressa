import 'package:flutter_riverpod/flutter_riverpod.dart';
// ignore_for_file: avoid_print

import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/providers/selected_child_provider.dart';
import 'package:progressa/data/models/grade_model.dart';
import 'package:progressa/data/models/attendance_model.dart';
import 'package:progressa/core/network/cache_helper.dart';
import 'package:progressa/data/models/academic_year_model.dart';
import 'package:progressa/data/models/academic_term_model.dart';
import 'package:progressa/data/models/school_class_model.dart';
import 'package:progressa/data/models/subject_model.dart';

final gradesProvider = FutureProvider<List<GradeModel>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final user = ref.watch(authStateProvider).value;
  final selectedChild = ref.watch(selectedChildProvider);

  String path = '/grades';
  String cacheKey = 'cached_grades_global';
  if (user?.role == 'parent' && selectedChild != null) {
    path += '?student_id=${selectedChild.id}';
    cacheKey = 'cached_grades_${selectedChild.id}';
  }

  return CacheHelper.guardWithCache<List<GradeModel>>(
    cacheKey: cacheKey,
    fetch: () async {
      final response = await apiClient.dio.get(path);
      var results = (response.data as List)
          .map((json) => GradeModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();

      // Client-side filter for teachers: only show grades for their assigned classes
      if (user?.role == 'teacher' && user?.classes != null) {
        final teacherClassIds = user!.classes
            .map((SchoolClassModel c) => c.id)
            .toSet();
        results = results
            .where(
              (g) =>
                  g.schoolClassId != null &&
                  teacherClassIds.contains(g.schoolClassId),
            )
            .toList();
      }

      return results;
    },
    fromJson: (json) => (json as List)
        .map((item) => GradeModel.fromJson(Map<String, dynamic>.from(item)))
        .toList(),
    toJson: (list) => list.map((item) => item.toJson()).toList(),
  );
});

final attendancesProvider = FutureProvider<List<AttendanceModel>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final user = ref.watch(authStateProvider).value;
  final selectedChild = ref.watch(selectedChildProvider);

  String path = '/attendance';
  String cacheKey = 'cached_attendance_global_v2';
  if (user?.role == 'parent' && selectedChild != null) {
    path += '?student_id=${selectedChild.id}';
    cacheKey = 'cached_attendance_${selectedChild.id}';
  }

  return CacheHelper.guardWithCache<List<AttendanceModel>>(
    cacheKey: cacheKey,
    fetch: () async {
      try {
        final response = await apiClient.dio.get(path);
        var results = (response.data as List)
            .map(
              (json) =>
                  AttendanceModel.fromJson(Map<String, dynamic>.from(json)),
            )
            .toList();

        // Client-side filter for teachers: only show attendance for their assigned classes
        if (user?.role == 'teacher' && user?.classes != null) {
          final teacherClassIds = user!.classes
              .map((SchoolClassModel c) => c.id)
              .toSet();
          results = results
              .where(
                (a) =>
                    a.schoolClassId != null &&
                    teacherClassIds.contains(a.schoolClassId),
              )
              .toList();
        }

        return results;
      } catch (e, s) {
        print('Error fetching/parsing attendance: $e');
        print(s);
        rethrow;
      }
    },
    fromJson: (json) => (json as List)
        .map(
          (item) => AttendanceModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(),
    toJson: (list) => list.map((item) => item.toJson()).toList(),
  );
});

final academicYearsProvider = FutureProvider<List<AcademicYearModel>>((
  ref,
) async {
  final apiClient = ref.watch(apiClientProvider);
  return CacheHelper.guardWithCache<List<AcademicYearModel>>(
    cacheKey: 'cached_academic_years',
    fetch: () async {
      try {
        final response = await apiClient.dio.get('/academic-years');
        return (response.data as List)
            .map(
              (json) =>
                  AcademicYearModel.fromJson(Map<String, dynamic>.from(json)),
            )
            .toList();
      } catch (e, s) {
        print('Error fetching academic years: $e');
        print(s);
        rethrow;
      }
    },
    fromJson: (json) => (json as List)
        .map(
          (item) => AcademicYearModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(),
    toJson: (list) =>
        list.map((item) => item.id).toList(), // Simplified cache for lists
  );
});

final academicTermsProvider = FutureProvider<List<AcademicTermModel>>((
  ref,
) async {
  final apiClient = ref.watch(apiClientProvider);
  return CacheHelper.guardWithCache<List<AcademicTermModel>>(
    cacheKey: 'cached_academic_terms',
    fetch: () async {
      try {
        final response = await apiClient.dio.get('/academic-terms');
        return (response.data as List)
            .map(
              (json) =>
                  AcademicTermModel.fromJson(Map<String, dynamic>.from(json)),
            )
            .toList();
      } catch (e, s) {
        print('Error fetching academic terms: $e');
        print(s);
        rethrow;
      }
    },
    fromJson: (json) => (json as List)
        .map(
          (item) => AcademicTermModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(),
    toJson: (list) => list.map((item) => item.id).toList(),
  );
});

final submitBulkGradesProvider = Provider((ref) {
  final apiClient = ref.watch(apiClientProvider);

  return (
    int subjectId,
    int? termId,
    int? classId,
    String? description,
    List<Map<String, dynamic>> grades,
  ) async {
    final response = await apiClient.dio.post(
      '/grades/bulk',
      data: {
        'subject_id': subjectId,
        'academic_term_id': termId,
        'school_class_id': classId,
        'description': description,
        'grades': grades,
      },
    );
    return response.statusCode == 201;
  };
});

final submitBulkAttendanceProvider = Provider((ref) {
  final apiClient = ref.watch(apiClientProvider);

  return (
    DateTime date,
    String? session,
    int? schoolClassId,
    List<Map<String, dynamic>> attendances,
  ) async {
    final response = await apiClient.dio.post(
      '/attendance/bulk',
      data: {
        'date': date.toIso8601String().split('T').first,
        'session': session,
        'school_class_id': schoolClassId,
        'attendances': attendances,
      },
    );
    return response.statusCode == 201;
  };
});

final classesProvider = FutureProvider<List<SchoolClassModel>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  return CacheHelper.guardWithCache<List<SchoolClassModel>>(
    cacheKey: 'cached_classes_global',
    fetch: () async {
      try {
        final response = await apiClient.dio.get('/classes');
        return (response.data as List)
            .map(
              (json) =>
                  SchoolClassModel.fromJson(Map<String, dynamic>.from(json)),
            )
            .toList();
      } catch (e, s) {
        print('Error fetching classes: $e');
        print(s);
        rethrow;
      }
    },
    fromJson: (json) => (json as List)
        .map(
          (item) => SchoolClassModel.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList(),
    toJson: (list) => list.map((item) => item.toJson()).toList(),
  );
});

final subjectsProvider = FutureProvider<List<SubjectModel>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.dio.get('/subjects');
  if (response.statusCode == 200) {
    return (response.data as List)
        .map((j) => SubjectModel.fromJson(Map<String, dynamic>.from(j)))
        .toList();
  }
  return [];
});

final classGradesProvider = FutureProvider.family<List<GradeModel>, int>((
  ref,
  classId,
) async {
  final grades = await ref.watch(gradesProvider.future);
  return grades.where((g) => g.schoolClassId == classId).toList();
});
