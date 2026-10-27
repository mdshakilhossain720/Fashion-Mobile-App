import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/router/routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/widgets/custom_search_bar.dart';
import '../../cart/cart_provider.dart';
import '../../notifications/notifications_provider.dart';

/// Home header: wordmark, welcome line, notification + cart, search entry.
class AppHeader extends ConsumerWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final unread = ref.watch(unreadNotificationsProvider);
    final cartCount = ref.watch(cartCountProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.sm,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.appName,
                      style: AppTheme.display(context.text.headlineMedium)
                          .copyWith(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 7,
                            color: c.textPrimary,
                            height: 1,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppConstants.tagline,
                      style: context.text.bodySmall?.copyWith(
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              _HeaderIcon(
                icon: LucideIcons.bell,
                count: unread,
                tooltip: 'Notifications',
                onTap: () => context.push(Routes.notifications),
              ),
              _HeaderIcon(
                icon: LucideIcons.shoppingBag,
                count: cartCount,
                tooltip: 'Cart',
                onTap: () => context.go(Routes.cart),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: Hero(
              tag: 'search-bar',
              child: Material(
                type: MaterialType.transparency,
                child: CustomSearchBar(
                  readOnly: true,
                  onTap: () => context.push(Routes.search),
                  trailing: Icon(
                    LucideIcons.slidersHorizontal,
                    size: 18,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.icon,
    required this.count,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final int count;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        offset: const Offset(6, -6),
        child: Icon(icon, size: 22),
      ),
    );
  }
}
