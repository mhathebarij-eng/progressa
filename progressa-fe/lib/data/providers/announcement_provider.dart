import 'package:flutter_riverpod/flutter_riverpod.dart';
// ignore_for_file: avoid_print

import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/models/announcement_model.dart';
import 'package:progressa/core/storage/local_store.dart';
import 'dart:convert';

final announcementsProvider =
    AsyncNotifierProvider<AnnouncementsNotifier, List<AnnouncementModel>>(
      AnnouncementsNotifier.new,
    );

class AnnouncementsNotifier extends AsyncNotifier<List<AnnouncementModel>> {
  static const String cacheKey = 'cached_announcements';

  @override
  Future<List<AnnouncementModel>> build() async {
    final apiClient = ref.watch(apiClientProvider);

    try {
      final response = await apiClient.dio.get('/announcements');

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        // Save to cache
        await LocalStore.saveData(cacheKey, jsonEncode(data));
        return data
            .map(
              (json) =>
                  AnnouncementModel.fromJson(Map<String, dynamic>.from(json)),
            )
            .toList();
      }
    } catch (e, stack) {
      print('Error loading announcements: $e');
      print(stack);
      // Offline fallback
      final cachedData = await LocalStore.getData(cacheKey); // Added await
      if (cachedData != null) {
        try {
          final List<dynamic> data = jsonDecode(cachedData);
          return data
              .map(
                (json) =>
                    AnnouncementModel.fromJson(Map<String, dynamic>.from(json)),
              )
              .toList();
        } catch (e) {
          print('Error parsing cached announcements: $e');
        }
      }
    }
    return [];
  }

  Future<void> createAnnouncement({
    required dynamic title,
    required dynamic body,
    int? schoolClassId,
    String type = 'special',
    DateTime? startDate,
    DateTime? endDate,
    String priority = 'normal',
  }) async {
    state = const AsyncValue.loading();
    try {
      final apiClient = ref.watch(apiClientProvider);
      await apiClient.dio.post(
        '/announcements',
        data: {
          'title': title,
          'body': body,
          'school_class_id': schoolClassId,
          'type': type,
          'start_date': startDate?.toIso8601String(),
          'end_date': endDate?.toIso8601String(),
          'priority': priority,
        },
      );
      ref.invalidateSelf();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteAnnouncement(int id) async {
    state = const AsyncValue.loading();
    try {
      final apiClient = ref.watch(apiClientProvider);
      await apiClient.dio.delete('/announcements/$id');
      ref.invalidateSelf();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
