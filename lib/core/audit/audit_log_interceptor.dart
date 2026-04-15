import 'package:dio/dio.dart';
import 'audit_log_service.dart';

/// Dio interceptor that automatically audits every API call.
class AuditLogInterceptor extends Interceptor {
  final AuditLogService _logger;

  // Stores the start time keyed by a call ID placed in request extras.
  static const _callIdKey = '_audit_call_id';
  static const _startTimeKey = '_audit_start_time';

  AuditLogInterceptor({AuditLogService? logger})
      : _logger = logger ?? AuditLogService();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final callId = _logger.logApiRequest(
      method: options.method,
      url: options.uri.toString(),
      body: options.data,
    );

    // Embed call ID and start time into the request extras so we can read
    // them back in onResponse / onError.
    options.extra[_callIdKey] = callId;
    options.extra[_startTimeKey] = DateTime.now().millisecondsSinceEpoch;

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final extras = response.requestOptions.extra;
    final callId = extras[_callIdKey] as String? ?? 'unknown';
    final startMs = extras[_startTimeKey] as int? ?? 0;
    final durationMs = DateTime.now().millisecondsSinceEpoch - startMs;

    _logger.logApiResponse(
      callId: callId,
      method: response.requestOptions.method,
      url: response.requestOptions.uri.toString(),
      statusCode: response.statusCode,
      durationMs: durationMs,
      body: response.data,
    );

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final extras = err.requestOptions.extra;
    final callId = extras[_callIdKey] as String? ?? 'unknown';
    final startMs = extras[_startTimeKey] as int? ?? 0;
    final durationMs = DateTime.now().millisecondsSinceEpoch - startMs;

    _logger.logApiResponse(
      callId: callId,
      method: err.requestOptions.method,
      url: err.requestOptions.uri.toString(),
      statusCode: err.response?.statusCode,
      durationMs: durationMs,
      errorMessage: err.message ?? err.type.name,
      body: err.response?.data,
    );

    handler.next(err);
  }
}
