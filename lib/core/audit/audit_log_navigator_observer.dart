import 'package:flutter/material.dart';
import 'audit_log_service.dart';

/// A NavigatorObserver that logs screen push/pop/replace/remove events
/// to the central AuditLogService.
class AuditLogNavigatorObserver extends NavigatorObserver {
  final AuditLogService _logger;

  AuditLogNavigatorObserver({AuditLogService? logger})
      : _logger = logger ?? AuditLogService();

  String _nameOf(Route<dynamic>? route) {
    if (route is PageRoute) {
      return route.settings.name ?? route.runtimeType.toString();
    }
    return route?.settings.name ?? route?.runtimeType.toString() ?? 'Unknown';
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final name = _nameOf(route);
    // Skip anonymous/overlay routes that aren't real screens
    if (name.startsWith('_') || name == 'Unknown') return;
    _logger.logScreenOpen(name);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final name = _nameOf(route);
    if (name.startsWith('_') || name == 'Unknown') return;
    _logger.logScreenClose(name);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute != null) {
      final oldName = _nameOf(oldRoute);
      if (!oldName.startsWith('_') && oldName != 'Unknown') {
        _logger.logScreenClose(oldName);
      }
    }
    if (newRoute != null) {
      final newName = _nameOf(newRoute);
      if (!newName.startsWith('_') && newName != 'Unknown') {
        _logger.logScreenOpen(newName);
      }
    }
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final name = _nameOf(route);
    if (name.startsWith('_') || name == 'Unknown') return;
    _logger.logScreenClose(name);
  }
}
