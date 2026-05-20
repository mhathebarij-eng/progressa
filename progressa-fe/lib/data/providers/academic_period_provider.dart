import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/models/academic_year_model.dart';
import 'package:progressa/data/models/academic_term_model.dart';

final activePeriodProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.dio.get('/academic-periods/active');
  if (response.statusCode == 200) {
    return {
      'year': response.data['year'] != null
          ? AcademicYearModel.fromJson(
              Map<String, dynamic>.from(response.data['year']),
            )
          : null,
      'term': response.data['term'] != null
          ? AcademicTermModel.fromJson(
              Map<String, dynamic>.from(response.data['term']),
            )
          : null,
    };
  }
  return {'year': null, 'term': null};
});
