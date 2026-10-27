import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/mock/mock_content.dart';
import '../../data/models/content.dart';

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<AppNotification>>(
      NotificationsNotifier.new,
    );

final unreadNotificationsProvider = Provider<int>(
  (ref) => ref.watch(notificationsProvider).where((n) => !n.read).length,
);

class NotificationsNotifier extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() => mockNotifications;

  void markRead(String id) =>
      state = [for (final n in state) n.id == id ? n.markRead() : n];

  void markAllRead() => state = [for (final n in state) n.markRead()];

  void dismiss(String id) => state = state.where((n) => n.id != id).toList();
}
