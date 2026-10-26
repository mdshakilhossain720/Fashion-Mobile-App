import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/router/routes.dart';
import '../../core/widgets/empty_state_widget.dart';

/// Temporary stand-in for tab screens that haven't been built yet, so every
/// shell branch has a route.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyStateWidget(
        icon: icon,
        title: '$title is coming soon',
        message: "We're still stitching this page together.",
        actionLabel: 'Back to Home',
        onAction: () => context.go(Routes.home),
      ),
    );
  }
}

/// Convenience icons for the placeholder tabs.
abstract final class PlaceholderIcons {
  static const cart = LucideIcons.shoppingBag;
  static const profile = LucideIcons.user;
}
