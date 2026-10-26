import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../../data/models/product.dart';
import '../utils/context_ext.dart';

/// Pill option used for sizes, ratings and other single/multi selects.
class SelectChip extends StatelessWidget {
  const SelectChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.error = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Highlights the border when a required choice is missing.
  final bool error;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppDurations.fast,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 38),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? c.inverse : c.surface,
            borderRadius: AppRadius.chip,
            border: Border.all(
              color: selected ? c.inverse : (error ? c.sale : c.border),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: context.text.labelMedium?.copyWith(
              color: selected ? c.onInverse : c.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Circular colour swatch with a selection ring.
class ColorSwatchOption extends StatelessWidget {
  const ColorSwatchOption({
    super.key,
    required this.color,
    required this.selected,
    required this.onTap,
    this.showLabel = true,
  });

  final ProductColor color;
  final bool selected;
  final VoidCallback onTap;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: color.name,
      selected: selected,
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: AppDurations.fast,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? c.textPrimary : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color.color,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.border),
                ),
              ),
            ),
            if (showLabel) ...[
              const SizedBox(height: 4),
              Text(
                color.name,
                style: context.text.bodySmall?.copyWith(fontSize: 10.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
