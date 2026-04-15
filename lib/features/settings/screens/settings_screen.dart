import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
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
          IconButton(
            icon: Icon(Icons.notifications, color: Theme.of(context).colorScheme.onSurfaceVariant),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Editorial Header
              Text(
                'Cài đặt',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tùy chỉnh không gian sống số của bạn',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 40),

              // Cá nhân hóa
              _buildSectionTitle(context, 'Cá nhân hóa'),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    _buildSettingsRow(
                      context,
                      icon: Icons.translate,
                      iconBgColor: Theme.of(context).colorScheme.secondaryContainer,
                      iconColor: Theme.of(context).colorScheme.onSecondaryContainer,
                      title: 'Ngôn ngữ',
                      subtitle: 'Tiếng Việt',
                      trailing: Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.outlineVariant),
                    ),
                    const SizedBox(height: 8),
                    _buildSettingsRow(
                      context,
                      icon: Icons.dark_mode,
                      iconBgColor: Theme.of(context).colorScheme.primaryContainer,
                      iconColor: Theme.of(context).colorScheme.onPrimaryContainer,
                      title: 'Chế độ giao diện',
                      subtitle: 'Giao diện sáng',
                      trailing: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.light_mode, size: 16, color: Theme.of(context).colorScheme.primary),
                            ),
                            const SizedBox(width: 8),
                            Icon(Icons.dark_mode, size: 16, color: Theme.of(context).colorScheme.outlineVariant),
                            const SizedBox(width: 4),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Thông tin
              _buildSectionTitle(context, 'Thông tin'),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    _buildSettingsRow(
                      context,
                      icon: Icons.verified_user,
                      iconBgColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                      iconColor: Theme.of(context).colorScheme.onSurfaceVariant,
                      title: 'Chính sách bảo mật',
                      trailing: Icon(Icons.open_in_new, color: Theme.of(context).colorScheme.outlineVariant),
                    ),
                    const SizedBox(height: 8),
                    _buildSettingsRow(
                      context,
                      icon: Icons.description,
                      iconBgColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                      iconColor: Theme.of(context).colorScheme.onSurfaceVariant,
                      title: 'Điều khoản dịch vụ',
                      trailing: Icon(Icons.open_in_new, color: Theme.of(context).colorScheme.outlineVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Hành động
              _buildSectionTitle(context, 'Hành động'),
              Column(
                children: [
                  _buildActionButton(
                    context,
                    icon: Icons.logout,
                    label: 'Đăng xuất',
                    bgColor: Theme.of(context).colorScheme.surfaceContainerHigh,
                    textColor: Theme.of(context).colorScheme.onSurface,
                  ),
                  const SizedBox(height: 16),
                  _buildActionButton(
                    context,
                    icon: Icons.delete_forever,
                    label: 'Xóa tài khoản',
                    bgColor: Colors.transparent,
                    textColor: Theme.of(context).colorScheme.error,
                    borderColor: Theme.of(context).colorScheme.error.withValues(alpha: 0.2),
                  ),
                ],
              ),
              const SizedBox(height: 48),

              // App Version
              Center(
                child: Column(
                  children: [
                    Text(
                      'TingTing Version 2.4.0',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'MADE WITH HEART FOR SOLO LIVING',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        color: Theme.of(context).colorScheme.outlineVariant,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 120), // Padding for BottomNav
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 16.0),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildSettingsRow(
    BuildContext context, {
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String title,
    String? subtitle,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, {required IconData icon, required String label, required Color bgColor, required Color textColor, Color? borderColor}) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: borderColor != null ? Border.all(color: borderColor) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor),
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: textColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
