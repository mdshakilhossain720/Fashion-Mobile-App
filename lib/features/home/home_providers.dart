import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Active hero carousel page.
final heroIndexProvider = NotifierProvider<HeroIndexNotifier, int>(
  HeroIndexNotifier.new,
);

class HeroIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void set(int index) => state = index;
}

/// Demo flash-sale countdown. Restarts from a fixed duration each launch.
final flashSaleCountdownProvider =
    NotifierProvider<FlashSaleCountdown, Duration>(FlashSaleCountdown.new);

class FlashSaleCountdown extends Notifier<Duration> {
  static const _initial = Duration(hours: 5, minutes: 42, seconds: 18);

  @override
  Duration build() {
    final endsAt = DateTime.now().add(_initial);
    final timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final left = endsAt.difference(DateTime.now());
      state = left.isNegative ? Duration.zero : left;
    });
    ref.onDispose(timer.cancel);
    return _initial;
  }
}
