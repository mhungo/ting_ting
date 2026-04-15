import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/api_error.dart';
import '../bloc/history_bloc.dart';
import '../bloc/history_event.dart';
import '../bloc/history_state.dart';
import '../models/history_models.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _tabIndex = 0; // 0: My History, 1: Guardian History

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Theo dõi',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.read<HistoryBloc>().add(LoadHistoryData()),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<HistoryBloc, HistoryState>(
          builder: (context, state) {
            if (state is HistoryLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is HistoryError) {
              return _buildErrorState(context, state.error);
            }

            if (state is HistoryLoaded) {
              return _buildContent(context, state);
            }

            return const Center(child: Text('Đang chuẩn bị dữ liệu...'));
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, HistoryLoaded state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Text(
            'Lịch sử an toàn của bạn và người thân',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
        const SizedBox(height: 24),

        // Custom Tabs
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                _buildTab(context, 'Của tôi', _tabIndex == 0, () => setState(() => _tabIndex = 0)),
                _buildTab(context, 'Người tôi giám hộ', _tabIndex == 1, () => setState(() => _tabIndex = 1)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              context.read<HistoryBloc>().add(LoadHistoryData());
            },
            child: _tabIndex == 0
                ? _buildMyHistoryList(context, state.myHistory)
                : _buildGuardianHistoryList(context, state.guardianHistory),
          ),
        ),
      ],
    );
  }

  Widget _buildTab(BuildContext context, String text, bool isSelected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: isSelected
              ? BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                    ),
                  ],
                )
              : null,
          child: Center(
            child: Text(
              text,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMyHistoryList(BuildContext context, GroupedHistoryResponse history) {
    final List<Widget> items = [];

    // Current Period
    if (history.currentPeriod != null) {
      items.add(_buildSectionHeader(context, 'STREAK HIỆN TẠI'));
      items.add(_buildStreakSummary(context, history.currentPeriod!));
      
      for (var log in history.currentPeriod!.logs) {
        items.add(_buildTimelineItem(context, log, isPrimary: true));
        items.add(const SizedBox(height: 16));
      }
    }

    // Past Periods
    for (var period in history.pastPeriods) {
      items.add(const SizedBox(height: 24));
      items.add(_buildSectionHeader(context, 'STREAK QUÁ KHỨ (${period.startDate} - ${period.endDate})'));
      for (var log in period.logs) {
        items.add(_buildTimelineItem(context, log, isPrimary: false));
        items.add(const SizedBox(height: 16));
      }
    }

    if (items.isEmpty) {
      return _buildEmptyState(context, 'Bạn chưa có lịch sử check-in nào');
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
      children: items,
    );
  }

  Widget _buildGuardianHistoryList(BuildContext context, List<GuardianHistoryResponse> history) {
    if (history.isEmpty) {
      return _buildEmptyState(context, 'Bạn chưa giám hộ cho ai hoặc họ chưa có lịch sử');
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final g = history[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    child: Text(g.user.name.substring(0, 1).toUpperCase()),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    g.user.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            ...g.logs.map((log) => Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: _buildTimelineItem(context, log, isPrimary: true),
            )),
            const Divider(height: 32),
          ],
        );
      },
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0, top: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
      ),
    );
  }

  Widget _buildStreakSummary(BuildContext context, CheckinPeriodResponse period) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: Theme.of(context).colorScheme.primary, width: 4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TÌNH TRẠNG HIỆN TẠI',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      fontSize: 10,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                '${period.streakCount} Check-in liên tiếp',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.bolt, color: Theme.of(context).colorScheme.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(BuildContext context, CheckinLogResponse log, {required bool isPrimary}) {
    final DateFormat formatter = DateFormat('EEEE, HH:mm');
    final String timeStr = formatter.format(log.checkinTime);
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: log.isOnTime 
                  ? (isPrimary ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outline)
                  : Colors.orange,
                shape: BoxShape.circle,
                border: Border.all(color: Theme.of(context).colorScheme.surface, width: 3),
              ),
            ),
            Container(width: 1, height: 60, color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.2)),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                timeStr,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: isPrimary ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          log.isOnTime ? 'Check-in đúng hạn' : 'Check-in trễ',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        if (log.isOnTime)
                          Icon(Icons.check_circle, size: 16, color: Colors.teal.shade400)
                        else
                          Icon(Icons.warning, size: 16, color: Colors.orange.shade400),
                      ],
                    ),
                    if (log.locationName != null && log.locationName!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        log.locationName!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                    if (log.note != null && log.note!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        log.note!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_toggle_off, size: 64, color: Theme.of(context).colorScheme.outlineVariant),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, ApiError error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Không thể tải lịch sử',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              error.message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.read<HistoryBloc>().add(LoadHistoryData()),
              child: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }
}
