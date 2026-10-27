import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/price_label.dart';
import '../../../data/mock/mock_products.dart';
import '../../orders/orders_provider.dart';
import '../../orders/widgets/order_card.dart';
import '../support_chat_provider.dart';

final _time = DateFormat('h:mm a');

/// Round assistant avatar with an optional online dot.
class AssistantAvatar extends StatelessWidget {
  const AssistantAvatar({super.key, this.size = 40, this.online = false});

  final double size;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.inverse,
              border: Border.all(
                color: c.accent.withValues(alpha: 0.6),
                width: size > 30 ? 1.5 : 1,
              ),
            ),
            child: Icon(
              LucideIcons.sparkles,
              size: size * 0.46,
              color: c.accent,
            ),
          ),
          if (online)
            Positioned(
              right: -1,
              bottom: -1,
              child: Container(
                width: size * 0.3,
                height: size * 0.3,
                decoration: BoxDecoration(
                  color: c.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.background, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Compact pill for a suggested question, with a pressed state.
class SuggestionChip extends StatefulWidget {
  const SuggestionChip({super.key, required this.topic, required this.onTap});

  final SupportTopic topic;
  final VoidCallback onTap;

  @override
  State<SuggestionChip> createState() => _SuggestionChipState();
}

class _SuggestionChipState extends State<SuggestionChip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: widget.topic.label,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.95 : 1,
          duration: AppDurations.fast,
          child: AnimatedContainer(
            duration: AppDurations.fast,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _pressed ? c.accent.withValues(alpha: 0.16) : c.surface,
              borderRadius: AppRadius.chip,
              border: Border.all(color: _pressed ? c.accent : c.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.topic.emoji, style: const TextStyle(fontSize: 13)),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    widget.topic.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Empty-conversation hero with greeting and suggested questions.
class ChatWelcome extends StatelessWidget {
  const ChatWelcome({super.key, required this.onTopic, this.name});

  final ValueChanged<SupportTopic> onTopic;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 18
        ? 'Good afternoon'
        : 'Good evening';

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppDurations.slow,
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - t)),
          child: child,
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.xl),
          const _GlowAvatar(),
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: c.accent.withValues(alpha: 0.14),
              borderRadius: AppRadius.chip,
            ),
            child: Text(
              '👋  $greeting${name == null ? '' : ', ${name!.split(' ').first}'}',
              style: context.text.labelMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Hi! How can I help you today?',
            textAlign: TextAlign.center,
            style: AppTheme.display(context.text.headlineSmall),
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(
              'Find products, explore offers, or get help with your orders.',
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(color: c.textSecondary),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'SUGGESTED',
              style: context.text.labelSmall?.copyWith(
                color: c.textSecondary,
                letterSpacing: 1.4,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final t in SupportTopic.values)
                SuggestionChip(topic: t, onTap: () => onTopic(t)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Avatar with a slow, soft accent pulse behind it.
class _GlowAvatar extends StatefulWidget {
  const _GlowAvatar();

  @override
  State<_GlowAvatar> createState() => _GlowAvatarState();
}

class _GlowAvatarState extends State<_GlowAvatar>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, child) {
        final t = Curves.easeInOut.transform(_pulse.value);
        return Container(
          width: 112,
          height: 112,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: c.accent.withValues(alpha: 0.08 + 0.06 * t),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 86 + 6 * t,
            height: 86 + 6 * t,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: c.accent.withValues(alpha: 0.12),
            ),
            alignment: Alignment.center,
            child: child,
          ),
        );
      },
      child: const AssistantAvatar(size: 64),
    );
  }
}

/// A single chat message with avatar, timestamp and optional attachment.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    this.showAvatar = true,
    this.onFollowUp,
  });

  final ChatMessage message;

  /// False for consecutive assistant messages so avatars don't repeat.
  final bool showAvatar;
  final ValueChanged<SupportTopic>? onFollowUp;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final user = message.isUser;
    final maxWidth = math.min(context.screenSize.width * 0.76, 420.0);
    const r = Radius.circular(18);
    const tail = Radius.circular(6);

    final bubble = Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      decoration: BoxDecoration(
        color: user ? c.inverse : c.surface,
        border: user ? null : Border.all(color: c.border),
        borderRadius: BorderRadius.only(
          topLeft: r,
          topRight: r,
          bottomLeft: user ? r : tail,
          bottomRight: user ? tail : r,
        ),
      ),
      child: Column(
        crossAxisAlignment: user
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            message.text,
            style: context.text.bodyMedium?.copyWith(
              color: user ? c.onInverse : c.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _time.format(message.time),
                style: context.text.bodySmall?.copyWith(
                  fontSize: 10,
                  color: user
                      ? c.onInverse.withValues(alpha: 0.65)
                      : c.textSecondary,
                ),
              ),
              if (user) ...[
                const SizedBox(width: 4),
                Icon(LucideIcons.checkCheck, size: 12, color: c.accent),
              ],
            ],
          ),
        ],
      ),
    );

    return _EntranceTransition(
      fromRight: user,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Row(
          mainAxisAlignment: user
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!user) ...[
              showAvatar
                  ? const AssistantAvatar(size: 28)
                  : const SizedBox(width: 28),
              const SizedBox(width: AppSpacing.sm),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: user
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  bubble,
                  if (message.attachment == ChatAttachment.products) ...[
                    const SizedBox(height: AppSpacing.sm),
                    ChatProductStrip(
                      underBudget: message.text.contains('1,000'),
                    ),
                  ],
                  if (message.attachment == ChatAttachment.order) ...[
                    const SizedBox(height: AppSpacing.sm),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: const ChatOrderCard(),
                    ),
                  ],
                  if (message.followUps.isNotEmpty && onFollowUp != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs + 2,
                      runSpacing: AppSpacing.xs + 2,
                      children: [
                        for (final t in message.followUps)
                          SuggestionChip(topic: t, onTap: () => onFollowUp!(t)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Slides and fades a new message in from its own side.
class _EntranceTransition extends StatelessWidget {
  const _EntranceTransition({required this.child, required this.fromRight});

  final Widget child;
  final bool fromRight;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppDurations.medium,
      curve: Curves.easeOutCubic,
      child: child,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset((fromRight ? 24 : -24) * (1 - t), 8 * (1 - t)),
          child: child,
        ),
      ),
    );
  }
}

/// Three bouncing dots inside an assistant bubble.
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: 'Shop Assistant is typing',
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const AssistantAvatar(size: 28),
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: c.surface,
                border: Border.all(color: c.border),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                  bottomLeft: Radius.circular(6),
                ),
              ),
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(width: 5),
                      _dot(c.textSecondary, (_c.value - i * 0.15) % 1),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(Color color, double phase) {
    final lift = math.max(0.0, math.sin(phase * math.pi * 2));
    return Transform.translate(
      offset: Offset(0, -4 * lift),
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.45 + 0.55 * lift),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Horizontally scrolling product suggestions inside the chat.
class ChatProductStrip extends StatelessWidget {
  const ChatProductStrip({super.key, this.underBudget = false});

  final bool underBudget;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final products =
        (underBudget
                ? mockProducts.where((p) => p.price < 1000)
                : mockProducts.where((p) => p.isTrending || p.isBestSeller))
            .take(6)
            .toList();

    return SizedBox(
      height: 214,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, i) {
          final p = products[i];
          return Material(
            color: c.surfaceElevated,
            borderRadius: AppRadius.card,
            child: InkWell(
              borderRadius: AppRadius.card,
              onTap: () => context.push(Routes.product(p.id)),
              child: Container(
                width: 132,
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  borderRadius: AppRadius.card,
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppNetworkImage(
                        p.imageUrl,
                        compactFallback: true,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelMedium,
                    ),
                    const SizedBox(height: 2),
                    PriceLabel(
                      price: p.price,
                      originalPrice: p.originalPrice,
                      size: PriceSize.small,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Latest order snapshot linking to its details.
class ChatOrderCard extends ConsumerWidget {
  const ChatOrderCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final orders = ref.watch(ordersProvider);
    if (orders.isEmpty) {
      return Text('No orders yet.', style: context.text.bodySmall);
    }
    final o = orders.first;
    return Material(
      color: c.surfaceElevated,
      borderRadius: AppRadius.card,
      child: InkWell(
        borderRadius: AppRadius.card,
        onTap: () => context.push(Routes.order(o.id)),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.card,
            border: Border.all(color: c.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(LucideIcons.package, size: 16, color: c.accent),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      o.id,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                  ),
                  OrderStatusBadge(o.status),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                '${o.itemCount} items · ${formatBdt(o.total)}',
                style: context.text.bodySmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: AppRadius.chip,
                child: LinearProgressIndicator(
                  value: (o.trackingStep + 1) / 5,
                  minHeight: 4,
                  color: c.accent,
                  backgroundColor: c.border,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${o.trackingStep + 1}/5 · '
                      '${_trackingLabel(o.trackingStep)}',
                      style: context.text.bodySmall?.copyWith(fontSize: 11),
                    ),
                  ),
                  Text(
                    'View details',
                    style: context.text.labelMedium?.copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: c.accent,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _trackingLabel(int step) => const [
    'Order placed',
    'Confirmed',
    'Shipped',
    'Out for delivery',
    'Delivered',
  ][step.clamp(0, 4)];
}

/// Rounded composer with an animated send button.
class ChatComposer extends StatefulWidget {
  const ChatComposer({super.key, required this.onSend, this.enabled = true});

  final ValueChanged<String> onSend;
  final bool enabled;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final has = _controller.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _send() {
    if (!_hasText || !widget.enabled) return;
    widget.onSend(_controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final canSend = _hasText && widget.enabled;

    return Container(
      decoration: BoxDecoration(
        color: c.background,
        border: Border(top: BorderSide(color: c.border)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.sm,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) {
                  _send();
                  _focus.requestFocus();
                },
                decoration: InputDecoration(
                  hintText: 'Ask about products, orders…',
                  prefixIcon: const Icon(LucideIcons.messageSquare, size: 18),
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.cardLarge,
                    borderSide: BorderSide(color: c.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadius.cardLarge,
                    borderSide: BorderSide(color: c.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppRadius.cardLarge,
                    borderSide: BorderSide(color: c.textPrimary, width: 1.2),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Tooltip(
              message: 'Send',
              child: AnimatedScale(
                scale: canSend ? 1 : 0.9,
                duration: AppDurations.fast,
                curve: Curves.easeOutBack,
                child: Material(
                  color: canSend ? c.inverse : c.surface,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: canSend ? _send : null,
                    child: SizedBox.square(
                      dimension: 46,
                      child: AnimatedSwitcher(
                        duration: AppDurations.fast,
                        transitionBuilder: (child, a) => RotationTransition(
                          turns: Tween(begin: -0.1, end: 0.0).animate(a),
                          child: FadeTransition(opacity: a, child: child),
                        ),
                        child: Icon(
                          LucideIcons.sendHorizontal,
                          key: ValueKey(canSend),
                          size: 19,
                          color: canSend ? c.onInverse : c.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small centered day divider, e.g. "Today".
class ChatDayLabel extends StatelessWidget {
  const ChatDayLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: AppRadius.chip,
          ),
          child: Text(
            label,
            style: context.text.bodySmall?.copyWith(fontSize: 11),
          ),
        ),
      ),
    );
  }
}
