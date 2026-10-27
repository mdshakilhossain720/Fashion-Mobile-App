import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/address.dart';
import '../../../data/models/order.dart';
import '../checkout_provider.dart';

/// Step dots joined by a line that fills as the shopper progresses.
class CheckoutProgress extends StatelessWidget {
  const CheckoutProgress({super.key, required this.step, this.onStepTap});

  final CheckoutStep step;

  /// Called for completed steps only, so shoppers can jump back.
  final ValueChanged<CheckoutStep>? onStepTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const steps = CheckoutStep.values;
    final progress = step.index / (steps.length - 1);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.md,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slot = constraints.maxWidth / steps.length;
          final lineWidth = constraints.maxWidth - slot;
          return Stack(
            children: [
              Positioned(
                top: 13,
                left: slot / 2,
                width: lineWidth,
                child: Container(height: 2, color: c.border),
              ),
              Positioned(
                top: 13,
                left: slot / 2,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: progress),
                  duration: AppDurations.slow,
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => Container(
                    height: 2,
                    width: lineWidth * v,
                    color: c.inverse,
                  ),
                ),
              ),
              Row(
                children: [
                  for (final s in steps)
                    Expanded(
                      child: _StepDot(
                        step: s,
                        done: s.index < step.index,
                        active: s == step,
                        onTap: s.index < step.index && onStepTap != null
                            ? () => onStepTap!(s)
                            : null,
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.step,
    required this.done,
    required this.active,
    this.onTap,
  });

  final CheckoutStep step;
  final bool done;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final filled = done || active;
    return Semantics(
      label: '${step.title} step${done ? ', completed' : ''}',
      selected: active,
      button: onTap != null,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            AnimatedContainer(
              duration: AppDurations.medium,
              curve: Curves.easeOutCubic,
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: filled ? c.inverse : c.background,
                shape: BoxShape.circle,
                border: Border.all(
                  color: filled ? c.inverse : c.border,
                  width: 1.5,
                ),
                boxShadow: active
                    ? [
                        BoxShadow(
                          color: c.accent.withValues(alpha: 0.45),
                          blurRadius: 0,
                          spreadRadius: 4,
                        ),
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: AppDurations.fast,
                transitionBuilder: (child, a) =>
                    ScaleTransition(scale: a, child: child),
                child: done
                    ? Icon(
                        LucideIcons.check,
                        key: const ValueKey('done'),
                        size: 14,
                        color: c.onInverse,
                      )
                    : Text(
                        '${step.index + 1}',
                        key: const ValueKey('n'),
                        style: context.text.labelMedium?.copyWith(
                          color: filled ? c.onInverse : c.textSecondary,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 6),
            AnimatedDefaultTextStyle(
              duration: AppDurations.fast,
              style: context.text.labelMedium!.copyWith(
                fontSize: 11,
                color: filled ? c.textPrimary : c.textSecondary,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
              child: Text(step.title, maxLines: 1),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bordered, tappable card with a radio-style indicator.
class SelectableCard extends StatelessWidget {
  const SelectableCard({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.leading,
    this.trailing,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: AnimatedContainer(
        duration: AppDurations.medium,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: selected ? c.surfaceElevated : c.surface,
          borderRadius: AppRadius.card,
          border: Border.all(
            color: selected ? c.textPrimary : c.border,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: c.shadow,
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadius.card,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: RadioDot(selected: selected),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(child: child),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RadioDot extends StatelessWidget {
  const RadioDot({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedContainer(
      duration: AppDurations.fast,
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? c.textPrimary : c.textSecondary,
          width: selected ? 6 : 1.5,
        ),
      ),
    );
  }
}

class AddressCard extends StatelessWidget {
  const AddressCard({
    super.key,
    required this.address,
    required this.selected,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
  });

  final SavedAddress address;
  final bool selected;
  final VoidCallback onSelect;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final icon = switch (address.label) {
      AddressLabel.home => LucideIcons.house,
      AddressLabel.work => LucideIcons.briefcase,
      AddressLabel.other => LucideIcons.mapPin,
    };

    return SelectableCard(
      selected: selected,
      onTap: onSelect,
      trailing: PopupMenuButton<String>(
        tooltip: 'Address options',
        padding: EdgeInsets.zero,
        icon: Icon(
          LucideIcons.ellipsisVertical,
          size: 18,
          color: c.textSecondary,
        ),
        onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'edit', child: Text('Edit')),
          PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(icon, size: 15, color: c.accent),
              Text(address.label.title, style: context.text.titleSmall),
              if (address.isDefault) const _Tag('Default'),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(address.fullName, style: context.text.bodyMedium),
          Text(address.singleLine, style: context.text.bodySmall),
          Text(address.phone, style: context.text.bodySmall),
        ],
      ),
    );
  }
}

class ShippingOptionCard extends StatelessWidget {
  const ShippingOptionCard({
    super.key,
    required this.option,
    required this.fee,
    required this.selected,
    required this.onTap,
  });

  final DeliveryOption option;

  /// Fee after free-delivery rules apply.
  final int fee;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final express = option == DeliveryOption.express;
    final arrives = DateTime.now().add(Duration(days: express ? 2 : 5));

    return SelectableCard(
      selected: selected,
      onTap: onTap,
      leading: _IconTile(
        icon: express ? LucideIcons.zap : LucideIcons.truck,
        color: express ? c.accent : c.textPrimary,
      ),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            fee == 0 ? 'Free' : formatBdt(fee),
            style: context.text.titleMedium?.copyWith(
              color: fee == 0 ? c.success : null,
            ),
          ),
          if (fee == 0 && option.fee > 0)
            Text(
              formatBdt(option.fee),
              style: context.text.bodySmall?.copyWith(
                decoration: TextDecoration.lineThrough,
              ),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(option.title, style: context.text.titleSmall),
              if (express) const _Tag('Fastest'),
            ],
          ),
          const SizedBox(height: 2),
          Text(option.eta, style: context.text.bodySmall),
          Text(
            'Est. arrival ${formatDate(arrives)}',
            style: context.text.bodySmall?.copyWith(
              color: c.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentOptionCard extends StatelessWidget {
  const PaymentOptionCard({
    super.key,
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, color, description) = paymentStyle(context, method);
    return SelectableCard(
      selected: selected,
      onTap: onTap,
      leading: _IconTile(icon: icon, color: color),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(method.title, style: context.text.titleSmall),
              if (method != PaymentMethod.cod) const _Tag('Demo'),
            ],
          ),
          const SizedBox(height: 2),
          Text(description, style: context.text.bodySmall),
        ],
      ),
    );
  }
}

/// Icon, tint and short description for a payment method.
(IconData, Color, String) paymentStyle(BuildContext context, PaymentMethod m) =>
    switch (m) {
      PaymentMethod.cod => (
        LucideIcons.banknote,
        context.colors.success,
        'Pay in cash when your order arrives',
      ),
      PaymentMethod.bkash => (
        LucideIcons.smartphone,
        const Color(0xFFE2136E),
        'Mobile wallet · preview only',
      ),
      PaymentMethod.nagad => (
        LucideIcons.wallet,
        const Color(0xFFF26522),
        'Mobile wallet · preview only',
      ),
      PaymentMethod.card => (
        LucideIcons.creditCard,
        const Color(0xFF41709B),
        'Visa, Mastercard, Amex · preview only',
      ),
    };

class _IconTile extends StatelessWidget {
  const _IconTile({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: c.accent.withValues(alpha: 0.18),
        borderRadius: AppRadius.chip,
      ),
      child: Text(
        label.toUpperCase(),
        style: context.text.labelSmall?.copyWith(
          fontSize: 9,
          color: c.textPrimary,
        ),
      ),
    );
  }
}

/// Informational banner, e.g. the demo-only payment notice.
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({
    super.key,
    required this.message,
    this.icon = LucideIcons.info,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: c.accent.withValues(alpha: 0.12),
        borderRadius: AppRadius.card,
        border: Border.all(color: c.accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: c.textPrimary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: context.text.bodySmall?.copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Review-step block with a title and an Edit action.
class ReviewSection extends StatelessWidget {
  const ReviewSection({
    super.key,
    required this.title,
    required this.child,
    this.onEdit,
  });

  final String title;
  final Widget child;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: AppRadius.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: context.text.titleMedium)),
              if (onEdit != null)
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(LucideIcons.pencil, size: 14),
                  label: const Text('Edit'),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: child,
          ),
        ],
      ),
    );
  }
}
