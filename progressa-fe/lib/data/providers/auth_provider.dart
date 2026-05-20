import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/core/network/api_client.dart';
import 'package:progressa/data/models/user_model.dart';
import 'package:progressa/data/repositories/auth_repository.dart';
import 'package:progressa/core/storage/local_store.dart';
import 'package:progressa/main.dart' show notificationService;
import 'package:dio/dio.dart';
import 'dart:convert';

enum LoginResult { success, failure, requiresTwoFactor }

final apiClientProvider = Provider((ref) => ApiClient(ref));
final authRepositoryProvider = Provider((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthRepositoryImpl(apiClient);
});

final authStateProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
      final authRepository = ref.watch(authRepositoryProvider);
      return AuthNotifier(authRepository);
    });

class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthRepository authRepository;
  static const String cacheKey = 'cached_user';

  AuthNotifier(this.authRepository) : super(const AsyncValue.loading()) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    state = const AsyncValue.loading();
    try {
      final user = await authRepository.getMe().timeout(
        const Duration(seconds: 10),
      );
      if (user != null) {
        await LocalStore.saveData(cacheKey, jsonEncode(user.toJson()));
        state = AsyncValue.data(user);
        // Register FCM token with backend on app launch if user is logged in
        await notificationService.registerTokenWithBackend(
          authRepository.apiClient.dio,
        );
      } else {
        state = const AsyncValue.data(null);
      }
    } catch (e) {
      final is401 = e is DioException && e.response?.statusCode == 401;

      if (is401) {
        await LocalStore.clearData(cacheKey);
        await authRepository.apiClient.storage.delete(key: 'auth_token');
        state = const AsyncValue.data(null);
      } else {
        final cachedData = LocalStore.getData(cacheKey);
        if (cachedData != null) {
          try {
            final user = UserModel.fromJson(jsonDecode(cachedData));
            state = AsyncValue.data(user);
          } catch (_) {
            state = const AsyncValue.data(null);
          }
        } else {
          state = const AsyncValue.data(null);
        }
      }
    }
  }

  Future<LoginResult> login(String email, String password) async {
    try {
      final token = await authRepository.login(email, password);
      if (token != null) {
        final user = await authRepository.getMe();
        state = AsyncValue.data(user);
        if (user != null) {
          // Register FCM token with backend after successful login
          await notificationService.registerTokenWithBackend(
            authRepository.apiClient.dio,
          );
        }
        return user != null ? LoginResult.success : LoginResult.failure;
      }
      return LoginResult.failure;
    } on TwoFactorRequiredException catch (_) {
      return LoginResult.requiresTwoFactor;
    } catch (e) {
      return LoginResult.failure;
    }
  }

  Future<void> logout() async {
    // Remove FCM token from backend before logout
    await notificationService.removeTokenFromBackend(
      authRepository.apiClient.dio,
    );
    await authRepository.logout();
    await _clearAuth();
  }

  Future<void> forceLogout() async {
    await _clearAuth();
  }

  Future<void> _clearAuth() async {
    await LocalStore.clearData(cacheKey);
    await authRepository.apiClient.storage.delete(key: 'auth_token');
    state = const AsyncValue.data(null);
  }

  Future<bool> forgotPassword(String email) async {
    try {
      return await authRepository.forgotPassword(email);
    } catch (e) {
      return false;
    }
  }

  Future<bool> resetPassword(String email, String code, String password) async {
    try {
      return await authRepository.resetPassword(email, code, password);
    } catch (e) {
      return false;
    }
  }

  Future<bool> enable2fa() async {
    try {
      return await authRepository.enable2fa();
    } catch (e) {
      return false;
    }
  }

  Future<bool> confirm2fa(String code) async {
    try {
      return await authRepository.confirm2fa(code);
    } catch (e) {
      return false;
    }
  }

  Future<bool> disable2fa() async {
    try {
      return await authRepository.disable2fa();
    } catch (e) {
      return false;
    }
  }

  Future<bool> verify2fa(String email, String code) async {
    try {
      final token = await authRepository.verify2fa(email, code);
      if (token != null) {
        final user = await authRepository.getMe();
        state = AsyncValue.data(user);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> generateQrToken(
    int targetUserId, {
    String? parentCin,
  }) async {
    try {
      return await authRepository.generateQrToken(
        targetUserId,
        parentCin: parentCin,
      );
    } catch (e) {
      if (e is DioException && e.response?.data != null) {
        final message = e.response?.data['message'];
        throw Exception(message ?? 'Failed to generate QR token');
      }
      rethrow;
    }
  }

  Future<bool> loginWithQrToken(String token) async {
    try {
      final authToken = await authRepository.loginWithQrToken(token);
      if (authToken != null) {
        final user = await authRepository.getMe();
        state = AsyncValue.data(user);
        if (user != null) {
          await notificationService.registerTokenWithBackend(
            authRepository.apiClient.dio,
          );
        }
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
