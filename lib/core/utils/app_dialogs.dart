import 'package:flutter/material.dart';
import '../network/api_error.dart';

class AppDialogs {
  static void showError(BuildContext context, ApiError error) {
    showDialog(
      context: context,
      builder: (context) => _BaseErrorDialog(
        title: _getTitleFromCode(error.code),
        message: error.message,
        code: error.code,
      ),
    );
  }

  static String _getTitleFromCode(String code) {
    switch (code) {
      case 'ALREADY_EXISTS':
      case 'CONFLICT':
        return 'Thông tin đã tồn tại';
      case 'UNAUTHORIZED':
      case 'TOKEN_EXPIRED':
        return 'Phiên làm việc hết hạn';
      case 'NOT_FOUND':
        return 'Không tìm thấy';
      case 'TIMEOUT':
      case 'CONNECTION_ERROR':
        return 'Lỗi kết nối';
      default:
        return 'Đã xảy ra lỗi';
    }
  }
}

class _BaseErrorDialog extends StatelessWidget {
  final String title;
  final String message;
  final String code;

  const _BaseErrorDialog({
    required this.title,
    required this.message,
    required this.code,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.error_outline_rounded,
                    color: theme.colorScheme.error,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 24),
              child: Text(
                message,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (code == 'CONFIG_NOT_FOUND')
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      // Navigate to config screen?
                    },
                    child: const Text('Cấu hình ngay'),
                  ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.onSurface,
                  ),
                  child: const Text('Đóng'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
