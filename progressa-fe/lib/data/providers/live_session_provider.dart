import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/models/timetable_model.dart';

final liveSessionProvider = FutureProvider.autoDispose<TimetableModel?>((
  ref,
) async {
  final apiClient = ref.watch(apiClientProvider);
  final user = ref.watch(authStateProvider).value;

  if (user?.role != 'teacher') {
    return null;
  }

  try {
    final response = await apiClient.dio.get('/timetables/current-session');
    if (response.statusCode == 200 && response.data['active'] == true) {
      return TimetableModel.fromJson(response.data['session']);
    }
  } catch (e) {
    // Fail silently or log error
  }
  return null;
});
