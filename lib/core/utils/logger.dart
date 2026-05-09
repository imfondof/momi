import 'dart:developer' as developer;

abstract class AppLogger {
  static bool _enabled = true;

  static void enable() => _enabled = true;
  static void disable() => _enabled = false;

  static void info(String message, {String tag = 'Momi'}) {
    if (_enabled) developer.log(message, name: tag);
  }

  static void error(String message, {Object? error, StackTrace? stackTrace, String tag = 'Momi'}) {
    if (_enabled) developer.log(message, name: tag, error: error, stackTrace: stackTrace);
  }

  static void debug(String message, {String tag = 'Momi'}) {
    if (_enabled) developer.log(message, name: tag, level: 500);
  }
}
