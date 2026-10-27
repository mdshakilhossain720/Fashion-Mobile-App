import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../utils/context_ext.dart';

enum ButtonVariant { filled, outlined }

/// Full-width primary action with loading state and optional icon.
class CustomPrimaryButton extends StatelessWidget {
  const CustomPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.variant = ButtonVariant.filled,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final ButtonVariant variant;
  final double height;

  @override
  Widget build(BuildContext context) {
    final filled = variant == ButtonVariant.filled;
    final fg = filled ? context.colors.onInverse : context.colors.textPrimary;

    final child = AnimatedSwitcher(
      duration: AppDurations.fast,
      child: loading
          ? SizedBox(
              key: const ValueKey('loading'),
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: fg),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
    );

    final size = Size.fromHeight(height);
    // Keep the enabled styling while loading; taps are ignored.
    final action = loading ? () {} : onPressed;
    return filled
        ? FilledButton(
            onPressed: action,
            style: FilledButton.styleFrom(minimumSize: size),
            child: child,
          )
        : OutlinedButton(
            onPressed: action,
            style: OutlinedButton.styleFrom(minimumSize: size),
            child: child,
          );
  }
}

/// Round icon button used over images and in headers.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.size = 40,
    this.iconSize = 19,
    this.background,
    this.foreground,
    this.tooltip,
    this.elevated = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final Color? background;
  final Color? foreground;
  final String? tooltip;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final button = Material(
      color: background ?? c.surface,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      elevation: elevated ? 2 : 0,
      shadowColor: c.shadow,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox.square(
          dimension: size,
          child: Icon(icon, size: iconSize, color: foreground ?? c.textPrimary),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}
