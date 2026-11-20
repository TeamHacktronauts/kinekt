import 'package:flutter/foundation.dart';

enum LogLevel { info, warning, error, success }

class RuntimeLogEntry {
  final DateTime timestamp;
  final String category;
  final String message;
  final LogLevel level;
  final Map<String, dynamic>? metadata;

  const RuntimeLogEntry({
    required this.timestamp,
    required this.category,
    required this.message,
    this.level = LogLevel.info,
    this.metadata,
  });

  String get formattedTime {
    final h = timestamp.hour.toString().padLeft(2, '0');
    final m = timestamp.minute.toString().padLeft(2, '0');
    final s = timestamp.second.toString().padLeft(2, '0');
    final ms = timestamp.millisecond.toString().padLeft(3, '0');
    return '$h:$m:$s.$ms';
  }

  @override
  String toString() => '[$formattedTime][$category][${level.name.toUpperCase()}] $message';
}

/// Centralized Runtime Logging Service for Kinekt.
///
/// Records runtime events (BlazePose 33-joint extractions, frame latency,
/// IMU pitch/roll alignment, rep counting, fault alerts, TTS voice reflex,
/// DPDP 2KB serialization, and Google AI Studio Gemini API calls).
///
/// Accessible live in the console via `debugPrint` and live on-device via
/// `RuntimeDebugSheet`.
class RuntimeLogService {
  static final RuntimeLogService _instance = RuntimeLogService._internal();
  factory RuntimeLogService() => _instance;
  RuntimeLogService._internal();

  static const int maxLogs = 300;
  final ValueNotifier<List<RuntimeLogEntry>> logsNotifier =
      ValueNotifier<List<RuntimeLogEntry>>([]);

  void log(
    String category,
    String message, {
    LogLevel level = LogLevel.info,
    Map<String, dynamic>? metadata,
  }) {
    final entry = RuntimeLogEntry(
      timestamp: DateTime.now(),
      category: category.toUpperCase(),
      message: message,
      level: level,
      metadata: metadata,
    );

    debugPrint(entry.toString());

    final current = List<RuntimeLogEntry>.from(logsNotifier.value);
    if (current.length >= maxLogs) {
      current.removeAt(0);
    }
    current.add(entry);
    logsNotifier.value = current;
  }

  void clear() {
    logsNotifier.value = [];
  }

  String exportLogsAsText() {
    return logsNotifier.value.map((e) => e.toString()).join('\n');
  }
}
