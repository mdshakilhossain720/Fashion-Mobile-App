import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main()` with an instance loaded before `runApp`.
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider must be overridden'),
);

abstract final class PrefKeys {
  static const themeMode = 'nova.themeMode';
  static const cart = 'nova.cart';
  static const wishlist = 'nova.wishlist';
  static const recentSearches = 'nova.recentSearches';
  static const user = 'nova.user';
  static const addresses = 'nova.addresses';
}
