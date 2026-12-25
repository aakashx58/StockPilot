import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Small app-wide logger.
///
/// Output goes to `flutter run` / `flutter logs` as `[I/auth] ...` and every
/// entry is also recorded with `dart:developer` for DevTools' Logging view.
/// Never log secrets (passwords, hashes).
abstract final class AppLogger {
  static const _namespace = 'stockpilot';

  /// `dart:developer` logging levels (same numbers as `package:logging`).
  static const int _fine = 500;
  static const int _info = 800;
  static const int _warning = 900;
  static const int _severe = 1000;

  /// Enabled in debug builds; set to false to silence output.
  static bool enabled = kDebugMode;

  static void debug(String message, {String tag = 'app'}) =>
      _write('D', message, tag: tag, level: _fine);

  static void info(String message, {String tag = 'app'}) =>
      _write('I', message, tag: tag, level: _info);

  static void warn(String message, {String tag = 'app'}) =>
      _write('W', message, tag: tag, level: _warning);

  static void error(
    String message, {
    String tag = 'app',
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!enabled) return;
    developer.log(
      message,
      name: '$_namespace.$tag',
      level: _severe,
      error: error,
      stackTrace: stackTrace,
    );
    debugPrint('[E/$tag] $message${error == null ? '' : ' — $error'}');
  }

  static void _write(
    String marker,
    String message, {
    required String tag,
    required int level,
  }) {
    if (!enabled) return;
    developer.log(message, name: '$_namespace.$tag', level: level);
    debugPrint('[$marker/$tag] $message');
  }
}
