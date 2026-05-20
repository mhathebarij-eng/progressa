import 'package:dio/dio.dart';
import 'package:progressa/core/storage/local_store.dart';
import 'package:progressa/core/utils/app_logger.dart';

class CacheInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.method != 'GET') {
      return handler.next(options);
    }

    // Check if we have cached data to show immediately or use as fallback
    final cachedData = LocalStore.getCache(options.uri.toString());
    if (cachedData != null) {
      AppLogger.debug('CACHE_HIT: ${options.uri}');
      // We don't return here because we want to also fetch fresh data (stale-while-revalidate)
      // unless we want to implement a strict offline-first policy.
      // For now, let's just use it as a fallback in onError.
    }

    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (response.requestOptions.method == 'GET' && response.statusCode == 200) {
      AppLogger.debug('CACHE_SAVE: ${response.requestOptions.uri}');
      LocalStore.saveCache(
        response.requestOptions.uri.toString(),
        response.data,
      );
    }
    return handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.requestOptions.method == 'GET') {
      final cachedData = LocalStore.getCache(err.requestOptions.uri.toString());
      if (cachedData != null) {
        AppLogger.debug(
          'CACHE_FALLBACK: serving cached data for ${err.requestOptions.uri}',
        );
        return handler.resolve(
          Response(
            requestOptions: err.requestOptions,
            data: cachedData,
            statusCode: 200,
          ),
        );
      }
    }
    return handler.next(err);
  }
}
