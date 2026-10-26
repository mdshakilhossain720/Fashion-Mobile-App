import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/shared_prefs_provider.dart';
import '../../data/mock/mock_images.dart';
import '../../data/models/content.dart';

/// Demo-only session. Nothing is sent anywhere; credentials are not stored.
final authProvider = NotifierProvider<AuthNotifier, DemoUser?>(
  AuthNotifier.new,
);

class AuthNotifier extends Notifier<DemoUser?> {
  @override
  DemoUser? build() {
    final raw = ref.read(sharedPrefsProvider).getString(PrefKeys.user);
    if (raw == null) return null;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return DemoUser(
        name: m['name'] as String,
        email: m['email'] as String,
        phone: (m['phone'] as String?) ?? '01712345678',
        avatarUrl: m['avatar'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> signIn(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final local = email.split('@').first.replaceAll(RegExp(r'[._-]'), ' ');
    final name = local.isEmpty
        ? 'NOVA Member'
        : local
            .split(' ')
            .where((w) => w.isNotEmpty)
            .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
            .join(' ');
    _set(DemoUser(name: name, email: email, avatarUrl: MockAvatars.a6));
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String phone,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    _set(DemoUser(name: name.trim(), email: email.trim(), phone: phone));
  }

  void signOut() {
    state = null;
    ref.read(sharedPrefsProvider).remove(PrefKeys.user);
  }

  void _set(DemoUser user) {
    state = user;
    ref.read(sharedPrefsProvider).setString(
          PrefKeys.user,
          jsonEncode({
            'name': user.name,
            'email': user.email,
            'phone': user.phone,
            'avatar': user.avatarUrl,
          }),
        );
  }
}
