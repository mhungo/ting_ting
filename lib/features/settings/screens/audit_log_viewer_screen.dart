import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/audit/audit_log_service.dart';
import '../../../core/audit/audit_log_entry.dart';

class AuditLogViewerScreen extends StatefulWidget {
  const AuditLogViewerScreen({super.key});

  @override
  State<AuditLogViewerScreen> createState() => _AuditLogViewerScreenState();
}

class _AuditLogViewerScreenState extends State<AuditLogViewerScreen> {
  final _service = AuditLogService();
  late StreamSubscription<AuditLogEntry> _subscription;
  final List<AuditLogEntry> _entries = [];

  AuditLogType? _filterType;
  AuditLogLevel? _filterLevel;
  bool _autoScroll = true;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Seed with existing entries
    _entries.addAll(_service.entries);

    // Subscribe to live updates
    _subscription = _service.stream.listen((entry) {
      if (mounted) {
        setState(() => _entries.add(entry));
        if (_autoScroll) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scrollController.hasClients) {
              _scrollController.animateTo(
                _scrollController.position.maxScrollExtent,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
            }
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  List<AuditLogEntry> get _filteredEntries {
    return _entries.where((e) {
      if (_filterType != null && e.type != _filterType) return false;
      if (_filterLevel != null && e.level != _filterLevel) return false;
      return true;
    }).toList();
  }

  void _copyAll() {
    final text = _filteredEntries.map((e) => e.toLogLine()).join('\n');
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied all logs to clipboard')),
    );
  }

  void _clear() {
    setState(() {
      _entries.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final filtered = _filteredEntries;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            const Icon(Icons.terminal, size: 20),
            const SizedBox(width: 8),
            const Text(
              'Audit Log',
              style: TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${filtered.length}',
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        actions: [
          // Auto-scroll toggle
          IconButton(
            tooltip: 'Auto-scroll',
            icon: Icon(
              _autoScroll ? Icons.arrow_downward : Icons.pause,
              color: _autoScroll ? Colors.greenAccent : Colors.grey,
            ),
            onPressed: () => setState(() => _autoScroll = !_autoScroll),
          ),
          // Copy
          IconButton(
            tooltip: 'Copy all',
            icon: const Icon(Icons.copy),
            onPressed: _copyAll,
          ),
          // Clear
          IconButton(
            tooltip: 'Clear',
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: _clear,
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Filter bar ──────────────────────────────────────────────────
          Container(
            color: const Color(0xFF161B22),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                _filterChip(
                  label: 'All',
                  selected: _filterType == null && _filterLevel == null,
                  onTap: () => setState(() {
                    _filterType = null;
                    _filterLevel = null;
                  }),
                ),
                const SizedBox(width: 8),
                _filterChip(
                  label: '📡 API',
                  selected: _filterType == AuditLogType.api,
                  onTap: () => setState(
                    () => _filterType = _filterType == AuditLogType.api ? null : AuditLogType.api,
                  ),
                ),
                const SizedBox(width: 8),
                _filterChip(
                  label: '📺 Screen',
                  selected: _filterType == AuditLogType.screen,
                  onTap: () => setState(
                    () => _filterType = _filterType == AuditLogType.screen ? null : AuditLogType.screen,
                  ),
                ),
                const SizedBox(width: 8),
                _filterChip(
                  label: '🔴 Error',
                  selected: _filterLevel == AuditLogLevel.error,
                  color: Colors.redAccent,
                  onTap: () => setState(
                    () => _filterLevel = _filterLevel == AuditLogLevel.error ? null : AuditLogLevel.error,
                  ),
                ),
              ],
            ),
          ),

          // ── Log list ────────────────────────────────────────────────────
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'No logs yet',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) => _LogRow(entry: filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    Color? color,
  }) {
    final c = color ?? Colors.white;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? c.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? c : Colors.white24,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? c : Colors.white54,
            fontSize: 12,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  final AuditLogEntry entry;

  const _LogRow({required this.entry});

  Color get _levelColor => switch (entry.level) {
        AuditLogLevel.error => Colors.redAccent,
        AuditLogLevel.warning => Colors.amber,
        AuditLogLevel.info => Colors.greenAccent,
      };

  Color get _typeColor => switch (entry.type) {
        AuditLogType.api => Colors.lightBlueAccent,
        AuditLogType.screen => Colors.purpleAccent,
      };

  @override
  Widget build(BuildContext context) {
    final ts = '${entry.timestamp.hour.toString().padLeft(2, '0')}:'
        '${entry.timestamp.minute.toString().padLeft(2, '0')}:'
        '${entry.timestamp.second.toString().padLeft(2, '0')}.'
        '${entry.timestamp.millisecond.toString().padLeft(3, '0')}';

    return InkWell(
      onLongPress: () {
        Clipboard.setData(ClipboardData(text: entry.toLogLine()));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Copied to clipboard')),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timestamp
            Text(
              ts,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 10,
                color: Colors.white.withValues(alpha: 0.3),
              ),
            ),
            const SizedBox(width: 8),
            // Level pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: _levelColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                entry.level.name[0].toUpperCase(),
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                  color: _levelColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 4),
            // Type pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: _typeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                entry.type == AuditLogType.api ? 'API' : 'SCR',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 10,
                  color: _typeColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Action
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.action,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: entry.level == AuditLogLevel.error
                          ? Colors.redAccent
                          : Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  if (entry.durationMs != null)
                    Text(
                      '${entry.durationMs}ms',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10,
                        color: _durationColor(entry.durationMs!),
                      ),
                    ),
                  if (entry.detail != null)
                    Text(
                      entry.detail!,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 10,
                        color: Colors.redAccent,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _durationColor(int ms) {
    if (ms < 200) return Colors.greenAccent;
    if (ms < 1000) return Colors.amber;
    return Colors.redAccent;
  }
}
