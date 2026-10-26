import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppTab { home, categories, wishlist, cart, profile }

/// Currently selected bottom-navigation tab. The shell keeps this in sync
/// with GoRouter's active branch so any widget can read it.
final navTabProvider = NotifierProvider<NavTabNotifier, AppTab>(
  NavTabNotifier.new,
);

class NavTabNotifier extends Notifier<AppTab> {
  @override
  AppTab build() => AppTab.home;

  void select(AppTab tab) {
    if (state != tab) state = tab;
  }
}
