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
      return DemoUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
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
    _set(
      DemoUser(
        name: name,
        email: email.trim(),
        avatarUrl: MockAvatars.a6,
        memberSince: DateTime.now(),
      ),
    );
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String phone,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    _set(
      DemoUser(
        name: name.trim(),
        email: email.trim(),
        phone: phone,
        memberSince: DateTime.now(),
      ),
    );
  }

  /// Simulates a profile save round-trip and persists the result locally.
  Future<void> updateProfile(DemoUser user) async {
    if (state == null) return;
    await Future<void>.delayed(const Duration(milliseconds: 800));
    _set(user);
  }

  void signOut() {
    state = null;
    ref.read(sharedPrefsProvider).remove(PrefKeys.user);
  }

  void _set(DemoUser user) {
    state = user;
    ref
        .read(sharedPrefsProvider)
        .setString(PrefKeys.user, jsonEncode(user.toJson()));
  }
}
