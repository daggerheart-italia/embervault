import 'package:logger/logger.dart';

/// App-wide logger. Never use `print()` — depend on this instead so log
/// output stays structured and can later be redirected to a file sink
/// (see [AppLogger.attachFileOutput]) without touching call sites.
class AppLogger {
  AppLogger._(this._logger);

  static final AppLogger instance = AppLogger._(
    Logger(
      printer: PrettyPrinter(
        methodCount: 1,
        errorMethodCount: 8,
        lineLength: 100,
        colors: true,
        printEmojis: false,
        dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
      ),
    ),
  );

  final Logger _logger;

  void d(String message) => _logger.d(message);
  void i(String message) => _logger.i(message);
  void w(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.w(message, error: error, stackTrace: stackTrace);
  void e(String message, [Object? error, StackTrace? stackTrace]) =>
      _logger.e(message, error: error, stackTrace: stackTrace);
}
