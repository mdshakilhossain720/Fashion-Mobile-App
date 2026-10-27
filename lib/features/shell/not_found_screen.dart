import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/router/routes.dart';
import '../../core/widgets/empty_state_widget.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, this.path});

  final String? path;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: EmptyStateWidget(
        icon: LucideIcons.compass,
        title: 'Page not found',
        message:
            "We couldn't find ${path ?? 'that page'}. "
            "Let's get you back to something beautiful.",
        actionLabel: 'Back to Home',
        onAction: () => context.go(Routes.home),
      ),
    );
  }
}
