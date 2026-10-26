import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/theme/app_spacing.dart';
import '../utils/context_ext.dart';

class QuantitySelector extends StatelessWidget {
  const QuantitySelector({
    super.key,
    required this.quantity,
    required this.onChanged,
    this.min = 1,
    this.max = 10,
    this.compact = false,
  });

  final int quantity;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dim = compact ? 30.0 : 40.0;

    Widget button(IconData icon, bool enabled, int next) => InkResponse(
          onTap: enabled ? () => onChanged(next) : null,
          radius: dim / 2,
          child: SizedBox.square(
            dimension: dim,
            child: Icon(
              icon,
              size: compact ? 14 : 16,
              color: enabled ? c.textPrimary : c.textSecondary.withValues(alpha: 0.4),
            ),
          ),
        );

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.chip,
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(LucideIcons.minus, quantity > min, quantity - 1),
          SizedBox(
            width: compact ? 22 : 30,
            child: AnimatedSwitcher(
              duration: AppDurations.fast,
              transitionBuilder: (child, a) =>
                  ScaleTransition(scale: a, child: child),
              child: Text(
                '$quantity',
                key: ValueKey(quantity),
                textAlign: TextAlign.center,
                style: context.text.titleSmall,
              ),
            ),
          ),
          button(LucideIcons.plus, quantity < max, quantity + 1),
        ],
      ),
    );
  }
}
