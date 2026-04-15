import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'audit_log_entry.dart';

/// Central singleton audit log service.
/// Writes structured entries to both the debug console and a rotating local file.
class AuditLogService {
  static final AuditLogService _instance = AuditLogService._internal();
  factory AuditLogService() => _instance;

  AuditLogService._internal();

  final _uuid = const Uuid();
  final List<AuditLogEntry> _inMemoryLogs = [];
  final _controller = StreamController<AuditLogEntry>.broadcast();
  IOSink? _fileSink;
  bool _initialized = false;

  /// In-memory log buffer (latest 500 entries).
  List<AuditLogEntry> get entries => List.unmodifiable(_inMemoryLogs);

  /// Live stream of new log entries.
  Stream<AuditLogEntry> get stream => _controller.stream;

  String _generateId() => _uuid.v4().substring(0, 8);

  // ---------------------------------------------------------------------------
  // Initialization
  // ---------------------------------------------------------------------------

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final dir = await getApplicationDocumentsDirectory();
      final logDir = Directory('${dir.path}/audit_logs');
      if (!await logDir.exists()) await logDir.create(recursive: true);

      final today = DateTime.now().toIso8601String().substring(0, 10);
      final logFile = File('${logDir.path}/audit_$today.log');
      _fileSink = logFile.openWrite(mode: FileMode.append);

      _fileSink?.writeln('=== TingTing Audit Log — ${DateTime.now().toIso8601String()} ===');

      if (kDebugMode) {
        debugPrint('[AuditLog] Initialized → ${logFile.path}');
      }
    } catch (e) {
      debugPrint('[AuditLog] File init failed: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Public log methods
  // ---------------------------------------------------------------------------

  /// Log an outgoing API request. Returns a call ID to finish with [logApiResponse].
  String logApiRequest({
    required String method,
    required String url,
    dynamic body,
  }) {
    final callId = _generateId();
    _writeEntry(AuditLogEntry(
      id: callId,
      type: AuditLogType.api,
      level: AuditLogLevel.info,
      action: '→ ${method.toUpperCase()} $url',
      metadata: {'method': method, 'url': url, 'phase': 'request'},
      timestamp: DateTime.now(),
      body: body,
    ));
    return callId;
  }

  /// Log a completed API response or error.
  void logApiResponse({
    required String callId,
    required String method,
    required String url,
    int? statusCode,
    required int durationMs,
    String? errorMessage,
    dynamic body,
  }) {
    _writeEntry(AuditLogEntry.api(
      id: callId,
      method: method,
      url: url,
      statusCode: statusCode,
      durationMs: durationMs,
      errorMessage: errorMessage,
      body: body,
    ));
  }

  /// Log a screen being opened (pushed).
  void logScreenOpen(String routeName) {
    _writeEntry(AuditLogEntry.screenOpen(
      id: _generateId(),
      routeName: routeName,
    ));
  }

  /// Log a screen being closed (popped).
  void logScreenClose(String routeName) {
    _writeEntry(AuditLogEntry.screenClose(
      id: _generateId(),
      routeName: routeName,
    ));
  }

  /// Log a custom event.
  void log({
    required AuditLogType type,
    required AuditLogLevel level,
    required String action,
    String? detail,
    Map<String, dynamic>? metadata,
  }) {
    _writeEntry(AuditLogEntry(
      id: _generateId(),
      type: type,
      level: level,
      action: action,
      detail: detail,
      metadata: metadata,
      timestamp: DateTime.now(),
    ));
  }

  // ---------------------------------------------------------------------------
  // Internal write
  // ---------------------------------------------------------------------------

  void _writeEntry(AuditLogEntry entry) {
    // Keep only last 500 in memory
    _inMemoryLogs.add(entry);
    if (_inMemoryLogs.length > 500) _inMemoryLogs.removeAt(0);

    // Emit to stream
    if (!_controller.isClosed) _controller.add(entry);

    // Console output
    if (kDebugMode) {
      final icon = switch (entry.level) {
        AuditLogLevel.error => '🔴',
        AuditLogLevel.warning => '🟡',
        AuditLogLevel.info => '🟢',
      };
      if (entry.type == AuditLogType.api) {
        debugPrint(entry.toClearApiLog());
      } else {
        debugPrint('[AuditLog] $icon ${entry.toLogLine()}');
      }
    }

    // File output
    try {
      _fileSink?.writeln(entry.toLogLine());
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Cleanup
  // ---------------------------------------------------------------------------

  Future<void> dispose() async {
    await _fileSink?.flush();
    await _fileSink?.close();
    await _controller.close();
  }

  /// Returns the file path of the current log file, for sharing/export.
  Future<String?> getCurrentLogPath() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final today = DateTime.now().toIso8601String().substring(0, 10);
      return '${dir.path}/audit_logs/audit_$today.log';
    } catch (_) {
      return null;
    }
  }
}
