import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

enum TingTingButtonType { primary, secondary, outline, text }

class TingTingButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final TingTingButtonType type;
  final IconData? icon;
  final Widget? customIcon;
  final bool isFullWidth;
  final bool isLoading;

  const TingTingButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.type = TingTingButtonType.primary,
    this.icon,
    this.customIcon,
    this.isFullWidth = true,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget buttonContent = Row(
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (customIcon != null) ...[
          customIcon!,
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          Icon(icon, size: 20),
          const SizedBox(width: 8),
        ],
        Text(
          text,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: _getTextColor(),
          ),
        ),
      ],
    );

    if (isLoading) {
      buttonContent = const SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    ButtonStyle style;

    switch (type) {
      case TingTingButtonType.primary:
        style = ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          shadowColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.4),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        );
        break;
      case TingTingButtonType.secondary:
        style = ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
          foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        );
        break;
      case TingTingButtonType.outline:
        style = OutlinedButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.onSurface,
          side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        );
        break;
      case TingTingButtonType.text:
        style = TextButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.primary,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        );
        break;
    }

    Widget button;
    if (type == TingTingButtonType.outline) {
      button = OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: style,
        child: buttonContent,
      );
    } else if (type == TingTingButtonType.text) {
      button = TextButton(
        onPressed: isLoading ? null : onPressed,
        style: style,
        child: buttonContent,
      );
    } else {
      button = ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: style,
        child: buttonContent,
      );
    }

    return isFullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }

  Color? _getTextColor() {
    switch (type) {
      case TingTingButtonType.primary:
        return TingTingTheme.onPrimary;
      case TingTingButtonType.secondary:
        return TingTingTheme.onSecondaryContainer;
      case TingTingButtonType.outline:
        return TingTingTheme.onSurface;
      case TingTingButtonType.text:
        return TingTingTheme.primary;
    }
  }
}
