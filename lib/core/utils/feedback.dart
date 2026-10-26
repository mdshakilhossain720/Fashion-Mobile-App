import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_colors.dart';

/// Shows a floating NOVA-styled snackbar, replacing any visible one.
void showAppSnack(
  BuildContext context,
  String message, {
  IconData? icon,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  HapticFeedback.selectionClick();
  final messenger = ScaffoldMessenger.of(context);
  final onColor = Theme.of(context).extension<NovaColors>()!.onInverse;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 2400),
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: onColor),
              const SizedBox(width: 12),
            ],
            Expanded(child: Text(message)),
          ],
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
      ),
    );
}
