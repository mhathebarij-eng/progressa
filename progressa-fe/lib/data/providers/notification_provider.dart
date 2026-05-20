import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/data/models/notification_model.dart';

final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<NotificationModel>>(
      NotificationsNotifier.new,
    );

class NotificationsNotifier extends AsyncNotifier<List<NotificationModel>> {
  @override
  Future<List<NotificationModel>> build() async {
    final apiClient = ref.watch(apiClientProvider);
    final response = await apiClient.dio.get('/notifications');

    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      return data
          .map(
            (json) =>
                NotificationModel.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();
    }
    return [];
  }

  Future<void> markAsRead(String id) async {
    final apiClient = ref.read(apiClientProvider);
    try {
      await apiClient.dio.patch('/notifications/$id/read');
      ref.invalidateSelf();
    } catch (e) {
      // Error handled by interceptor
    }
  }

  Future<void> deleteNotification(String id) async {
    final apiClient = ref.read(apiClientProvider);
    try {
      await apiClient.dio.delete('/notifications/$id');
      ref.invalidateSelf();
    } catch (e) {
      // Error handled by interceptor
    }
  }
}
