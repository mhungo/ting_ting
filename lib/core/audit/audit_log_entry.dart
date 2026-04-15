import 'dart:convert';

enum AuditLogType { api, screen }

enum AuditLogLevel { info, warning, error }

class AuditLogEntry {
  final String id;
  final AuditLogType type;
  final AuditLogLevel level;
  final String action;
  final String? detail;
  final Map<String, dynamic>? metadata;
  final DateTime timestamp;
  final int? durationMs;
  final dynamic body;

  const AuditLogEntry({
    required this.id,
    required this.type,
    required this.level,
    required this.action,
    this.detail,
    this.metadata,
    required this.timestamp,
    this.durationMs,
    this.body,
  });

  factory AuditLogEntry.api({
    required String id,
    required String method,
    required String url,
    int? statusCode,
    int? durationMs,
    String? errorMessage,
    dynamic body,
  }) {
    final level = switch (statusCode) {
      null => AuditLogLevel.error,
      >= 200 && < 300 => AuditLogLevel.info,
      >= 400 && < 500 => AuditLogLevel.warning,
      _ => AuditLogLevel.error,
    };

    return AuditLogEntry(
      id: id,
      type: AuditLogType.api,
      level: level,
      action: '${method.toUpperCase()} $url',
      detail: errorMessage,
      metadata: {
        'method': method,
        'url': url,
        if (statusCode != null) 'statusCode': statusCode,
        if (durationMs != null) 'durationMs': durationMs,
      },
      timestamp: DateTime.now(),
      durationMs: durationMs,
      body: body,
    );
  }

  factory AuditLogEntry.screenOpen({
    required String id,
    required String routeName,
  }) {
    return AuditLogEntry(
      id: id,
      type: AuditLogType.screen,
      level: AuditLogLevel.info,
      action: 'OPEN $routeName',
      metadata: {'routeName': routeName, 'event': 'push'},
      timestamp: DateTime.now(),
    );
  }

  factory AuditLogEntry.screenClose({
    required String id,
    required String routeName,
  }) {
    return AuditLogEntry(
      id: id,
      type: AuditLogType.screen,
      level: AuditLogLevel.info,
      action: 'CLOSE $routeName',
      metadata: {'routeName': routeName, 'event': 'pop'},
      timestamp: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'level': level.name,
        'action': action,
        if (detail != null) 'detail': detail,
        if (metadata != null) 'metadata': metadata,
        'timestamp': timestamp.toIso8601String(),
        if (durationMs != null) 'durationMs': durationMs,
        if (body != null) 'body': body,
      };

  String toJsonString() => jsonEncode(toJson());

  String toClearApiLog() {
    final dur = durationMs != null ? ' ($durationMs ms)' : '';
    final status = metadata?['statusCode'] != null ? ' [Status: ${metadata!['statusCode']}]' : '';
    final phase = metadata?['phase'] == 'request' ? '→ REQUEST' : '← RESPONSE';
    
    final StringBuffer sb = StringBuffer();
    sb.writeln('------------------------------------------------------------');
    sb.writeln('$phase: $action$dur$status');
    if (detail != null) sb.writeln('❌ Error: $detail');
    
    if (body != null) {
      sb.writeln('------------------------------------------------------------');
      sb.writeln('📦 Body:');
      try {
        const encoder = JsonEncoder.withIndent('  ');
        sb.writeln(encoder.convert(body));
      } catch (_) {
        sb.writeln(body.toString());
      }
    }
    sb.writeln('------------------------------------------------------------');
    return sb.toString();
  }

  String toLogLine() {
    final ts = timestamp.toIso8601String();
    final lvl = '[${level.name.toUpperCase().padRight(7)}]';
    final t = '[${type.name.toUpperCase().padRight(6)}]';
    final dur = durationMs != null ? ' (${durationMs}ms)' : '';
    
    String bodyStr = '';
    if (body != null) {
      try {
        const encoder = JsonEncoder.withIndent('  ');
        bodyStr = '\n📦 Body: ${encoder.convert(body)}';
      } catch (_) {
        bodyStr = '\n📦 Body: $body';
      }
    }

    return '$ts $lvl $t $action$dur${detail != null ? ' ❌ $detail' : ''}$bodyStr';
  }

  @override
  String toString() => toLogLine();
}
