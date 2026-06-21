import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

class LogEntry {
  final DateTime timestamp;
  final String level;
  final String message;
  final String? details;

  LogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
    this.details,
  });
}

class LogService extends ChangeNotifier {
  final List<LogEntry> _logs = [];
  final int maxLogCount = 200;

  List<LogEntry> get logs => List.unmodifiable(_logs);

  void info(String message, {String? details}) {
    _addLog('INFO', message, details);
  }

  void warning(String message, {String? details}) {
    _addLog('WARNING', message, details);
  }

  void error(String message, {String? details, Object? error, StackTrace? stackTrace}) {
    _addLog('ERROR', message, details);

    FirebaseCrashlytics.instance.recordError(
      error ?? Exception(message),
      stackTrace ?? StackTrace.current,
      reason: message,
      information: [
        if (details != null) details,
      ],
    );

    if (error != null) {
      developer.log('$message | Hata: $error', error: error, stackTrace: stackTrace);
    }
  }

  void _addLog(String level, String message, String? details) {
    final entry = LogEntry(
      timestamp: DateTime.now(),
      level: level,
      message: message,
      details: details,
    );
    _logs.insert(0, entry);
    if (_logs.length > maxLogCount) {
      _logs.removeRange(maxLogCount, _logs.length);
    }
    notifyListeners();
  }

  void clearLogs() {
    _logs.clear();
    notifyListeners();
  }
}