import 'package:flutter/foundation.dart';

class AppLogger {
  static const String _reset = '\x1B[0m';
  static const String _red = '\x1B[31m';
  static const String _green = '\x1B[32m';
  static const String _yellow = '\x1B[33m';
  static const String _blue = '\x1B[34m';
  static const String _cyan = '\x1B[36m';

  static void info(String message) {
    _log('$_green[INFO]$_reset $message');
  }

  static void warning(String message) {
    _log('$_yellow[WARNING]$_reset $message');
  }

  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    _log('$_red[ERROR]$_reset $message');
    if (error != null) _log('$_red[DETAILS]$_reset $error');
    if (stackTrace != null) _log('$_red[STACK]$_reset\n$stackTrace');
  }

  static void debug(String message) {
    if (kDebugMode) {
      _log('$_blue[DEBUG]$_reset $message');
    }
  }

  static void api(String method, String path, {int? statusCode, dynamic data}) {
    final color = (statusCode != null && statusCode >= 200 && statusCode < 300)
        ? _green
        : _red;

    _log('$_cyan[API]$_reset $method $path -> $color$statusCode$_reset');
    if (data != null && kDebugMode) {
      _log('$_cyan[DATA]$_reset $data');
    }
  }

  static void _log(String message) {
    // ignore: avoid_print
    print('${DateTime.now().toIso8601String().split('T').last} $message');
  }
}
