import 'package:progressa/core/network/api_client.dart';
import 'package:progressa/data/models/user_model.dart';

abstract class AuthRepository {
  ApiClient get apiClient;
  Future<String?> login(String email, String password);
  Future<UserModel?> getMe();
  Future<void> logout();
  Future<bool> forgotPassword(String email);
  Future<bool> resetPassword(String email, String code, String password);
  Future<bool> enable2fa();
  Future<bool> confirm2fa(String code);
  Future<bool> disable2fa();
  Future<String?> verify2fa(String email, String code);
  Future<Map<String, dynamic>?> generateQrToken(
    int targetUserId, {
    String? parentCin,
  });
  Future<String?> loginWithQrToken(String token);
}

class TwoFactorRequiredException implements Exception {
  final String email;
  TwoFactorRequiredException(this.email);
}

class AuthRepositoryImpl implements AuthRepository {
  @override
  final ApiClient apiClient;

  AuthRepositoryImpl(this.apiClient);

  @override
  Future<String?> login(String email, String password) async {
    final response = await apiClient.dio.post(
      '/login',
      data: {'email': email, 'password': password},
    );

    if (response.statusCode == 200) {
      final data = response.data;
      if (data['requires_two_factor'] == true) {
        throw TwoFactorRequiredException(data['email']);
      }

      final token = data['access_token'];
      await apiClient.storage.write(key: 'auth_token', value: token);
      return token;
    }
    return null;
  }

  @override
  Future<UserModel?> getMe() async {
    final response = await apiClient.dio.get('/me');
    if (response.statusCode == 200) {
      return UserModel.fromJson(response.data);
    }
    return null;
  }

  @override
  Future<void> logout() async {
    try {
      await apiClient.dio.post('/logout');
      await apiClient.storage.delete(key: 'auth_token');
    } catch (e) {
      // Handle error
    }
  }

  @override
  Future<bool> forgotPassword(String email) async {
    final response = await apiClient.dio.post(
      '/password/forgot',
      data: {'email': email},
    );
    return response.statusCode == 200;
  }

  @override
  Future<bool> resetPassword(String email, String code, String password) async {
    final response = await apiClient.dio.post(
      '/password/reset',
      data: {
        'email': email,
        'code': code,
        'password': password,
        'password_confirmation': password,
      },
    );
    return response.statusCode == 200;
  }

  @override
  Future<bool> enable2fa() async {
    final response = await apiClient.dio.post('/auth/2fa/enable');
    return response.statusCode == 200;
  }

  @override
  Future<bool> confirm2fa(String code) async {
    final response = await apiClient.dio.post(
      '/auth/2fa/confirm',
      data: {'code': code},
    );
    return response.statusCode == 200;
  }

  @override
  Future<bool> disable2fa() async {
    final response = await apiClient.dio.post('/auth/2fa/disable');
    return response.statusCode == 200;
  }

  @override
  Future<String?> verify2fa(String email, String code) async {
    final response = await apiClient.dio.post(
      '/auth/2fa/verify',
      data: {'email': email, 'code': code},
    );

    if (response.statusCode == 200) {
      final token = response.data['access_token'];
      await apiClient.storage.write(key: 'auth_token', value: token);
      return token;
    }
    return null;
  }

  @override
  Future<Map<String, dynamic>?> generateQrToken(
    int targetUserId, {
    String? parentCin,
  }) async {
    final response = await apiClient.dio.post(
      '/qr-login/generate',
      data: {'target_user_id': targetUserId, 'parent_cin': ?parentCin},
    );
    if (response.statusCode == 200) {
      return response.data;
    }
    return null;
  }

  @override
  Future<String?> loginWithQrToken(String token) async {
    final response = await apiClient.dio.post(
      '/qr-login/verify',
      data: {'token': token},
    );

    if (response.statusCode == 200) {
      final token = response.data['access_token'];
      await apiClient.storage.write(key: 'auth_token', value: token);
      return token;
    }
    return null;
  }
}
