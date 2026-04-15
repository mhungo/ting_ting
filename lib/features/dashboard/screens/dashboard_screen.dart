import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../common/widgets/tingting_card.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../repositories/dashboard_repository.dart';
import '../../../core/utils/app_dialogs.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback? onHistoryTap;

  const DashboardScreen({super.key, this.onHistoryTap});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DashboardBloc(repository: DashboardRepository())
        ..add(LoadDashboardData()),
      child: _DashboardContent(onHistoryTap: onHistoryTap),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final VoidCallback? onHistoryTap;

  const _DashboardContent({this.onHistoryTap});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: SafeArea(
        top: false, // Ensure appbar takes care of top but allow content behind nav bar if needed
        child: BlocConsumer<DashboardBloc, DashboardState>(
          listener: (context, state) {
            if (state is DashboardCheckinSuccess) {
              _showStatusDialog(
                context,
                title: 'TingTing! Bạn an toàn',
                message: state.message,
                isSuccess: true,
              );
            } else if (state is DashboardError) {
              AppDialogs.showError(context, state.error);
            }
          },
          builder: (context, state) {
            if (state is DashboardInitial || state is DashboardLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is DashboardLoaded || state is DashboardCheckinSuccess) {
              final data = state is DashboardLoaded
                  ? state.dashboardData
                  : (state as DashboardCheckinSuccess).dashboardData;

              final lastCheckin = data.status.lastCheckinAt != null
                  ? DateFormat('HH:mm').format(data.status.lastCheckinAt!.toLocal())
                  : 'Chưa check-in';

              return RefreshIndicator(
                onRefresh: () async {
                  final bloc = context.read<DashboardBloc>();
                  bloc.add(LoadDashboardData());
                  // Wait until state changes back to Loaded or Error
                  await bloc.stream.firstWhere(
                    (state) => state is DashboardLoaded || state is DashboardError,
                  );
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Greeting
                    const SizedBox(height: 16),
                    Text(
                      'Chào ${data.user.firstName},\nbạn vẫn ổn chứ?',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Hôm nay là một ngày tuyệt vời để giữ kết nối.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            letterSpacing: 0.5,
                          ),
                    ),

                    // Center Check-in Area
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 48.0),
                      child: Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Resonance Pulse Background
                            Container(
                              width: 256,
                              height: 256,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Theme.of(context)
                                    .colorScheme
                                    .primary
                                    .withValues(alpha: 0.05),
                              ),
                            ),
                            Container(
                              width: 320,
                              height: 320,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withValues(alpha: 0.1),
                                  width: 1,
                                ),
                              ),
                            ),

                            // Active Check-in Button
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: data.status.isCheckedInToday ? null : () {
                                  context.read<DashboardBloc>().add(SubmitCheckin());
                                },
                                customBorder: const CircleBorder(),
                                child: Container(
                                  width: 200,
                                  height: 200,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: data.status.isCheckedInToday
                                          ? [
                                              Colors.teal.shade400,
                                              Colors.teal.shade700,
                                            ]
                                          : [
                                              Theme.of(context).colorScheme.primary,
                                              Theme.of(context).colorScheme.primaryContainer,
                                            ],
                                    ),
                                    border: Border.all(
                                      color: Theme.of(context).colorScheme.surface,
                                      width: 8,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: (data.status.isCheckedInToday ? Colors.teal : Theme.of(context).colorScheme.primary)
                                            .withValues(alpha: 0.3),
                                        blurRadius: 24,
                                        offset: const Offset(0, 12),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        data.status.isCheckedInToday ? Icons.verified_rounded : Icons.favorite,
                                        size: 48,
                                        color: Theme.of(context).colorScheme.onPrimary,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        data.status.isCheckedInToday ? 'Đã\nCheck-in' : 'TingTing\nTôi ổn!',
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onPrimary,
                                              fontWeight: FontWeight.bold,
                                              height: 1.1,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Bottom Status Summary
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .secondaryContainer
                            .withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Theme.of(context)
                              .colorScheme
                              .secondary
                              .withValues(alpha: 0.1),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.secondaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_circle,
                              color: Theme.of(context).colorScheme.onSecondaryContainer,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Trạng thái hiện tại',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).colorScheme.onSurface,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                RichText(
                                  text: TextSpan(
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                    children: [
                                      const TextSpan(
                                          text: 'Hôm nay bạn đã check-in lúc '),
                                      TextSpan(
                                        text: lastCheckin,
                                        style: TextStyle(
                                          color: Theme.of(context).colorScheme.secondary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const TextSpan(
                                          text:
                                              '. Mọi người đều biết bạn đang an toàn.'),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Quick Action Cards
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TingTingCard(
                            backgroundColor: Theme.of(context).colorScheme.outline,
                            onTap: () {},
                            padding: const EdgeInsets.all(16),
                            child: SizedBox(
                              height: 100, // min height
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Icon(Icons.group,
                                      color: Colors.white,
                                      size: 32),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Người thân',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              )),
                                      Text('${data.network.activeFollowersCount} người đang theo dõi',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                  color: Colors.white.withValues(alpha: 0.7),
                                                  fontSize: 10)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TingTingCard(
                            backgroundColor: Theme.of(context).colorScheme.outline,
                            onTap: onHistoryTap,
                            padding: const EdgeInsets.all(16),
                            child: SizedBox(
                              height: 100, // min height
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Icon(Icons.history,
                                      color: Colors.white,
                                      size: 32),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Lịch sử',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              )),
                                      Text('${data.status.streakDays} ngày liên tục',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                  color: Colors.white.withValues(alpha: 0.7),
                                                  fontSize: 10)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 120), // Bottom padding for transparency behind the navigation bar (bar height is 80)
                  ],
                ),
              ),
            );
          }

          return const Center(child: Text('Lỗi tải dữ liệu.'));
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleSpacing: 24,
      leading: const SizedBox.shrink(),
      leadingWidth: 0,
      title: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              border: Border.all(
                  color: Theme.of(context).colorScheme.primaryContainer, width: 2),
            ),
            child: Icon(Icons.person, color: Theme.of(context).colorScheme.outline),
          ),
          const SizedBox(width: 12),
          Text(
            'TingTing',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
      actions: [
        BlocBuilder<DashboardBloc, DashboardState>(
          builder: (context, state) {
            bool hasUnread = false;
            if (state is DashboardLoaded) hasUnread = state.dashboardData.notifications.hasUnread;
            if (state is DashboardCheckinSuccess) hasUnread = state.dashboardData.notifications.hasUnread;

            return Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: Icon(Icons.notifications,
                        color: Theme.of(context).colorScheme.onSurfaceVariant),
                    onPressed: () {},
                  ),
                  if (hasUnread)
                    Positioned(
                      right: 12,
                      top: 12,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  void _showStatusDialog(
    BuildContext context, {
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Theme.of(context).colorScheme.surface,
        surfaceTintColor: isSuccess ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (isSuccess ? Colors.green : Colors.red).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSuccess ? Icons.check_circle_rounded : Icons.error_rounded,
                color: isSuccess ? Colors.green : Colors.red,
                size: 48,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              'Đã rõ',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.only(bottom: 16),
      ),
    );
  }
}
