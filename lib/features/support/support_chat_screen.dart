import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/context_ext.dart';
import '../auth/auth_provider.dart';
import '../profile/widgets/profile_widgets.dart';
import 'support_chat_provider.dart';
import 'widgets/chat_widgets.dart';

class SupportChatScreen extends ConsumerStatefulWidget {
  const SupportChatScreen({super.key});

  @override
  ConsumerState<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends ConsumerState<SupportChatScreen> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Keeps the newest message in view after it lays out.
  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: AppDurations.medium,
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _clear() async {
    final ok = await confirmAction(
      context,
      title: 'Clear chat?',
      message: 'This conversation will be removed from this device.',
      confirmLabel: 'Clear',
      destructive: true,
    );
    if (ok) ref.read(supportChatProvider.notifier).clear();
  }

  void _showHelp() {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      builder: (context) => const _HelpSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(supportChatProvider, (prev, next) {
      if (prev?.messages.length != next.messages.length ||
          prev?.typing != next.typing) {
        _scrollToEnd();
      }
    });

    final chat = ref.watch(supportChatProvider);
    final notifier = ref.read(supportChatProvider.notifier);
    final c = context.colors;
    final name = ref.watch(authProvider)?.name;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(LucideIcons.arrowLeft, size: 22),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.home),
        ),
        title: Row(
          children: [
            const AssistantAvatar(size: 38, online: true),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Shop Assistant', style: context.text.titleMedium),
                  Row(
                    children: [
                      Text(
                        'Online',
                        style: context.text.bodySmall?.copyWith(
                          color: c.success,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '  ·  Your shopping helper, available 24/7',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'More options',
            icon: const Icon(LucideIcons.ellipsisVertical, size: 20),
            onSelected: (v) => v == 'clear' ? _clear() : _showHelp(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'clear',
                enabled: !chat.isEmpty,
                child: const _MenuRow(LucideIcons.trash2, 'Clear Chat'),
              ),
              const PopupMenuItem(
                value: 'help',
                child: _MenuRow(LucideIcons.lifeBuoy, 'Help'),
              ),
            ],
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(color: c.border),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              behavior: HitTestBehavior.translucent,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: AnimatedSwitcher(
                    duration: AppDurations.medium,
                    child: chat.isEmpty
                        ? ListView(
                            key: const ValueKey('welcome'),
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.page,
                              AppSpacing.sm,
                              AppSpacing.page,
                              AppSpacing.xl,
                            ),
                            children: [
                              ChatWelcome(name: name, onTopic: notifier.ask),
                            ],
                          )
                        : ListView(
                            key: const ValueKey('thread'),
                            controller: _scroll,
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.page,
                              0,
                              AppSpacing.page,
                              AppSpacing.md,
                            ),
                            children: [
                              const ChatDayLabel(label: 'Today'),
                              for (final (i, m) in chat.messages.indexed)
                                MessageBubble(
                                  key: ValueKey(m.id),
                                  message: m,
                                  showAvatar:
                                      i == 0 || chat.messages[i - 1].isUser,
                                  // Follow-ups only on the latest reply.
                                  onFollowUp: i == chat.messages.length - 1
                                      ? notifier.ask
                                      : null,
                                ),
                              AnimatedSize(
                                duration: AppDurations.fast,
                                alignment: Alignment.topLeft,
                                child: chat.typing
                                    ? const TypingIndicator()
                                    : const SizedBox(width: double.infinity),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              'Demo assistant · sample answers only',
              style: context.text.bodySmall?.copyWith(fontSize: 10.5),
            ),
          ),
          ChatComposer(enabled: !chat.typing, onSend: notifier.send),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.icon, this.label);

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17),
        const SizedBox(width: AppSpacing.md),
        Text(label),
      ],
    );
  }
}

class _HelpSheet extends StatelessWidget {
  const _HelpSheet();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const rows = [
      (LucideIcons.phone, 'Call us', AppConstants.supportPhone),
      (LucideIcons.mail, 'Email', AppConstants.supportEmail),
      (LucideIcons.clock, 'Care hours', 'Every day, 10am – 10pm'),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Need more help?', style: context.text.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'Shop Assistant is a demo and shows sample answers. '
              'For anything else, our care team is here for you.',
              style: context.text.bodySmall,
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: AppRadius.card,
              ),
              child: Column(
                children: [
                  for (final (i, r) in rows.indexed) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Icon(r.$1, size: 18, color: c.accent),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(r.$2, style: context.text.bodyMedium),
                        ),
                        Flexible(
                          flex: 2,
                          child: Text(
                            r.$3,
                            textAlign: TextAlign.end,
                            style: context.text.titleSmall,
                          ),
                        ),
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
