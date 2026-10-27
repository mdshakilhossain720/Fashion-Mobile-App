import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';

import '../../app/theme/app_spacing.dart';
import '../utils/context_ext.dart';
import 'animated_count_badge.dart';

class NavDestination {
  const NavDestination(
    this.label,
    this.icon,
    this.selectedIcon, [
    this.badge = 0,
  ]);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badge;
}

/// Five-tab bar with a sliding accent indicator, bolder selected icons
/// and count badges.
class CustomBottomNavigation extends StatelessWidget {
  const CustomBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.wishlistCount = 0,
    this.cartCount = 0,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final int wishlistCount;
  final int cartCount;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final items = [
      const NavDestination('Home', LucideIcons.house, LucideIcons600.house),
      const NavDestination(
        'Categories',
        LucideIcons.layoutGrid,
        LucideIcons600.layoutGrid,
      ),
      NavDestination(
        'Wishlist',
        LucideIcons.heart,
        LucideIcons600.heart,
        wishlistCount,
      ),
      NavDestination(
        'Cart',
        LucideIcons.shoppingBag,
        LucideIcons600.shoppingBag,
        cartCount,
      ),
      const NavDestination('Profile', LucideIcons.user, LucideIcons600.user),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.background,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = constraints.maxWidth / items.length;
              const indicatorWidth = 22.0;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: AppDurations.medium,
                    curve: Curves.easeOutCubic,
                    top: 0,
                    left:
                        itemWidth * currentIndex +
                        (itemWidth - indicatorWidth) / 2,
                    child: Container(
                      width: indicatorWidth,
                      height: 3,
                      decoration: BoxDecoration(
                        color: c.accent,
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(3),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Expanded(
                          child: _NavItem(
                            item: items[i],
                            selected: i == currentIndex,
                            onTap: () => onTap(i),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NavDestination item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = selected ? c.textPrimary : c.textSecondary;

    return Semantics(
      selected: selected,
      button: true,
      label: item.badge > 0 ? '${item.label}, ${item.badge} items' : item.label,
      child: InkResponse(
        onTap: onTap,
        radius: 32,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.08 : 1,
              duration: AppDurations.medium,
              curve: Curves.easeOutBack,
              child: AnimatedCountBadge(
                count: item.badge,
                child: Icon(
                  selected ? item.selectedIcon : item.icon,
                  size: 22,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: AppDurations.fast,
              style: context.text.labelSmall!.copyWith(
                fontSize: 10.5,
                letterSpacing: 0.1,
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              child: Text(item.label, maxLines: 1),
            ),
          ],
        ),
      ),
    );
  }
}
