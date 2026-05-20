import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:progressa/core/utils/app_logger.dart';
import 'package:progressa/core/utils/toast_utils.dart';
import 'package:progressa/core/network/cache_interceptor.dart';
import 'package:progressa/data/providers/auth_provider.dart';

class ApiClient {
  final Dio dio;
  final FlutterSecureStorage storage;

  static String _defaultBaseUrl() {
    return 'https://progressa-dev-2026.loca.lt/api';
  }

  ApiClient(Ref ref)
    : dio = Dio(
        BaseOptions(
          baseUrl: _defaultBaseUrl(),
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 120),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'bypass-tunnel-reminder': 'true',
            'ngrok-skip-browser-warning': 'true',
          },
        ),
      ),
      storage = const FlutterSecureStorage() {
    dio.interceptors.addAll([
      CacheInterceptor(),
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final customUrl = await storage.read(key: 'custom_base_url');
          if (customUrl != null && customUrl.isNotEmpty) {
            options.baseUrl = customUrl;
          }
          final token = await storage.read(key: 'auth_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          AppLogger.debug('REQUEST[${options.method}] => ${options.uri}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          AppLogger.api(
            response.requestOptions.method,
            response.requestOptions.path,
            statusCode: response.statusCode,
          );
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          final statusCode = e.response?.statusCode;
          final path = e.requestOptions.path;
          final method = e.requestOptions.method;

          AppLogger.error('API_ERROR[$method] $path', e.message, e.stackTrace);

          String errorMessage = 'Erreur réseau';

          if (e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout) {
            errorMessage = 'Délai d\'attente dépassé';
          } else if (e.response != null) {
            final data = e.response?.data;
            if (data is Map) {
              // Laravel Validation Errors
              if (data['errors'] != null && data['errors'] is Map) {
                final errors = data['errors'] as Map;
                errorMessage = errors.values.first is List
                    ? (errors.values.first as List).first.toString()
                    : errors.values.first.toString();
              } else {
                errorMessage =
                    data['message'] ??
                    data['error'] ??
                    'Erreur serveur (${statusCode?.toString() ?? 'unknown'})';
              }
            }
          }

          if (statusCode == 502 || statusCode == 503 || statusCode == 504) {
            errorMessage =
                'Service Unavailable ($statusCode). Tunnel might be down. Try switching to Local IP (http://192.168.1.15:8000) in App Settings.';
          }

          if (statusCode == 401) {
            // Global 401 handling: force logout and redirect to login
            ref.read(authStateProvider.notifier).forceLogout();
          } else {
            ToastUtils.showError(errorMessage);
          }

          return handler.next(e);
        },
      ),
    ]);
  }

  Future<void> updateBaseUrl(String url) async {
    await storage.write(key: 'custom_base_url', value: url);
    dio.options.baseUrl = url;
  }
}
