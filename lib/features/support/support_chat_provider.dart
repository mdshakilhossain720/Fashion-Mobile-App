import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Quick questions offered on the welcome screen and above the composer.
enum SupportTopic {
  explore('🛍️', 'Explore Products'),
  budget('💰', 'Find Products Under ৳1,000'),
  track('📦', 'Track My Order'),
  delivery('🚚', 'Delivery Information'),
  returns('↩️', 'Return & Exchange'),
  human('💬', 'Talk to Support');

  const SupportTopic(this.emoji, this.label);
  final String emoji;
  final String label;
}

enum ChatRole { user, assistant }

/// Rich content rendered under an assistant bubble.
enum ChatAttachment { none, products, order }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.time,
    this.attachment = ChatAttachment.none,
    this.followUps = const [],
  });

  final String id;
  final ChatRole role;
  final String text;
  final DateTime time;
  final ChatAttachment attachment;
  final List<SupportTopic> followUps;

  bool get isUser => role == ChatRole.user;
}

class SupportChatState {
  const SupportChatState({this.messages = const [], this.typing = false});

  final List<ChatMessage> messages;

  /// Shows the assistant's typing indicator.
  final bool typing;

  bool get isEmpty => messages.isEmpty;
}

final supportChatProvider =
    NotifierProvider<SupportChatNotifier, SupportChatState>(
      SupportChatNotifier.new,
    );

/// Session-only chat state. Replies are canned UI placeholders so the
/// screen can be demonstrated; no AI service or backend is called.
class SupportChatNotifier extends Notifier<SupportChatState> {
  Timer? _reply;
  var _seq = 0;

  @override
  SupportChatState build() {
    ref.onDispose(() => _reply?.cancel());
    return const SupportChatState();
  }

  void ask(SupportTopic topic) => send(topic.label, topic: topic);

  void send(String text, {SupportTopic? topic}) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _reply?.cancel();
    state = SupportChatState(
      messages: [...state.messages, _message(ChatRole.user, trimmed)],
      typing: true,
    );
    _reply = Timer(const Duration(milliseconds: 1300), () {
      state = SupportChatState(
        messages: [...state.messages, _demoReply(topic ?? _guess(trimmed))],
      );
    });
  }

  void clear() {
    _reply?.cancel();
    state = const SupportChatState();
  }

  ChatMessage _message(
    ChatRole role,
    String text, {
    ChatAttachment attachment = ChatAttachment.none,
    List<SupportTopic> followUps = const [],
  }) => ChatMessage(
    id: 'm${_seq++}',
    role: role,
    text: text,
    time: DateTime.now(),
    attachment: attachment,
    followUps: followUps,
  );

  /// Loose keyword match so typed questions get a relevant demo reply.
  SupportTopic? _guess(String text) {
    final t = text.toLowerCase();
    if (t.contains('track') || t.contains('order')) return SupportTopic.track;
    if (t.contains('deliver') || t.contains('ship')) {
      return SupportTopic.delivery;
    }
    if (t.contains('return') ||
        t.contains('exchange') ||
        t.contains('refund')) {
      return SupportTopic.returns;
    }
    if (t.contains('1000') || t.contains('1,000') || t.contains('cheap')) {
      return SupportTopic.budget;
    }
    if (t.contains('product') || t.contains('show') || t.contains('new')) {
      return SupportTopic.explore;
    }
    if (t.contains('human') || t.contains('agent') || t.contains('support')) {
      return SupportTopic.human;
    }
    return null;
  }

  ChatMessage _demoReply(SupportTopic? topic) => switch (topic) {
    SupportTopic.explore => _message(
      ChatRole.assistant,
      'Here are a few pieces our shoppers love right now ✨',
      attachment: ChatAttachment.products,
      followUps: [SupportTopic.budget, SupportTopic.delivery],
    ),
    SupportTopic.budget => _message(
      ChatRole.assistant,
      'Great finds under ৳1,000 — easy on the wallet, big on style.',
      attachment: ChatAttachment.products,
      followUps: [SupportTopic.explore, SupportTopic.delivery],
    ),
    SupportTopic.track => _message(
      ChatRole.assistant,
      "Here's your most recent order. Tap it for the full timeline.",
      attachment: ChatAttachment.order,
      followUps: [SupportTopic.delivery, SupportTopic.human],
    ),
    SupportTopic.delivery => _message(
      ChatRole.assistant,
      'Inside Dhaka we deliver in 1–2 days, and 3–5 days elsewhere. '
      'Standard delivery is free on orders over ৳3,000.',
      followUps: [SupportTopic.track, SupportTopic.returns],
    ),
    SupportTopic.returns => _message(
      ChatRole.assistant,
      'You can return or exchange unworn items with tags within 7 '
      'days of delivery. Start a request from My Orders.',
      followUps: [SupportTopic.track, SupportTopic.human],
    ),
    SupportTopic.human => _message(
      ChatRole.assistant,
      'Our care team is available 10am–10pm. In this demo, live '
      'agents aren\'t connected, but you can reach them via the '
      'Help option in the menu.',
      followUps: [SupportTopic.delivery, SupportTopic.returns],
    ),
    null => _message(
      ChatRole.assistant,
      "I'm a demo assistant, so I can only show sample answers. "
      'Try one of these topics:',
      followUps: [
        SupportTopic.explore,
        SupportTopic.track,
        SupportTopic.returns,
      ],
    ),
  };
}
