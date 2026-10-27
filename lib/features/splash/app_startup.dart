import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/router/routes.dart';
import '../../data/mock/mock_content.dart';
import '../auth/auth_provider.dart';
import '../cart/cart_provider.dart';
import '../wishlist/wishlist_provider.dart';

/// Upper bound for network-dependent warm-up (fonts, hero image).
const _warmUpBudget = Duration(seconds: 4);

/// Prepares everything the first screen needs, then resolves where to land.
///
/// Never fails: warm-up steps all have runtime fallbacks, so a slow or
/// offline network only costs a little polish, never the launch itself.
final appStartupProvider = FutureProvider<String>((ref) async {
  // Restore the persisted session and bag so header badges are correct
  // on the very first frame of Home.
  ref.read(authProvider);
  ref.read(cartProvider);
  ref.read(wishlistProvider);

  try {
    await Future.wait([
      GoogleFonts.pendingFonts([
        GoogleFonts.playfairDisplay(),
        GoogleFonts.dmSans(),
      ]),
      _warmImage(mockBanners.first.imageUrl),
    ]).timeout(_warmUpBudget);
  } catch (e) {
    debugPrint('Startup warm-up skipped: $e');
  }

  // There is no onboarding or login gate: signed-out visitors browse as
  // guests and sign in from the Profile tab, so everyone lands on Home.
  return Routes.home;
});

/// Loads [url] into the image cache so the hero banner paints instantly.
Future<void> _warmImage(String url) {
  final completer = Completer<void>();
  final stream = CachedNetworkImageProvider(
    url,
  ).resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  void done() {
    if (!completer.isCompleted) completer.complete();
    // Detach after a frame so the cache can take ownership first
    // (mirrors `precacheImage`).
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => stream.removeListener(listener),
    );
  }

  listener = ImageStreamListener((_, _) => done(), onError: (_, _) => done());
  stream.addListener(listener);
  return completer.future;
}
