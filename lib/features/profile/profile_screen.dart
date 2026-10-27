import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../core/widgets/theme_toggle.dart';
import '../../data/models/address.dart';
import '../../data/models/content.dart';
import '../auth/auth_provider.dart';
import '../cart/cart_provider.dart';
import '../orders/orders_provider.dart';
import '../orders/widgets/order_card.dart';
import '../wishlist/wishlist_provider.dart';
import 'address_provider.dart';
import 'widgets/address_form_sheet.dart';
import 'widgets/profile_widgets.dart';
import 'widgets/sign_in_sheet.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  /// Width at which sections split into two columns.
  static const _wideBreakpoint = 840.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: user == null
          ? EmptyStateWidget(
              icon: LucideIcons.userRound,
              title: 'Sign in to your account',
              message: 'Track orders, save addresses and keep your wishlist in sync.',
              actionLabel: 'Sign In',
              onAction: () => showSignInSheet(context),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= _wideBreakpoint;
                const gap = SizedBox(height: AppSpacing.xl);

                final primary = [
                  _ProfileHeader(user: user),
                  gap,
                  const _Shortcuts(),
                  gap,
                  const _RecentOrders(),
                ];
                final secondary = [const _Addresses(), gap, const _Settings()];

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    AppSpacing.sm,
                    AppSpacing.page,
                    AppSpacing.xxl,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1100),
                      child: wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: Column(children: primary)),
                                const SizedBox(width: AppSpacing.xl),
                                Expanded(child: Column(children: secondary)),
                              ],
                            )
                          : Column(children: [...primary, gap, ...secondary]),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final DemoUser user;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final details = [
      (LucideIcons.mail, user.email),
      (LucideIcons.phone, user.phone),
      if (user.gender != null) (LucideIcons.user, user.gender!.label),
      if (user.dateOfBirth != null)
        (LucideIcons.cake, formatDate(user.dateOfBirth!)),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: AppRadius.cardLarge,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProfileAvatar(initials: user.initials, url: user.avatarUrl),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: context.text.headlineSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (user.memberSince != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Member since ${formatDate(user.memberSince!)}',
                        style: context.text.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          for (final (icon, value) in details)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                children: [
                  Icon(icon, size: 16, color: c.textSecondary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      value,
                      style: context.text.bodyMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () => context.push(Routes.editProfile),
            icon: const Icon(LucideIcons.pencil, size: 16),
            label: const Text('Edit Profile'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
            ),
          ),
        ],
      ),
    );
  }
}

class _Shortcuts extends ConsumerWidget {
  const _Shortcuts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = [
      (
        LucideIcons.package,
        'Orders',
        ref.watch(ordersProvider).length,
        () => context.push(Routes.orders),
      ),
      (
        LucideIcons.heart,
        'Wishlist',
        ref.watch(wishlistProvider).length,
        () => context.go(Routes.wishlist),
      ),
      (
        LucideIcons.shoppingBag,
        'Bag',
        ref.watch(cartCountProvider),
        () => context.go(Routes.cart),
      ),
    ];

    return Row(
      children: [
        for (final (i, (icon, label, count, onTap)) in items.indexed) ...[
          if (i > 0) const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Semantics(
              button: true,
              label: '$label, $count',
              excludeSemantics: true,
              child: Material(
                color: context.colors.surface,
                borderRadius: AppRadius.card,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.lg,
                    ),
                    child: Column(
                      children: [
                        Icon(icon, size: 22),
                        const SizedBox(height: AppSpacing.sm),
                        Text('$count', style: context.text.titleLarge),
                        Text(label, style: context.text.bodySmall),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _RecentOrders extends ConsumerWidget {
  const _RecentOrders();

  static const _limit = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);

    return ProfileSection(
      title: 'My Orders',
      actionLabel: orders.length > _limit ? 'View All' : null,
      onAction: () => context.push(Routes.orders),
      padded: orders.isEmpty,
      child: orders.isEmpty
          ? Row(
              children: [
                Icon(
                  LucideIcons.package,
                  size: 20,
                  color: context.colors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.md),
                const Expanded(child: Text('You have no orders yet.')),
                TextButton(
                  onPressed: () => context.go(Routes.home),
                  child: const Text('Shop now'),
                ),
              ],
            )
          : ColoredBox(
              color: context.colors.background,
              child: Column(
                children: [
                  for (final (i, o) in orders.take(_limit).indexed) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.md),
                    OrderCard(
                      order: o,
                      onTap: () => context.push(Routes.order(o.id)),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _Addresses extends ConsumerWidget {
  const _Addresses();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses = ref.watch(addressesProvider);

    return ProfileSection(
      title: 'Addresses',
      actionLabel: 'Add New',
      onAction: () => showAddressForm(context),
      padded: false,
      child: addresses.isEmpty
          ? ProfileTile(
              icon: LucideIcons.mapPin,
              title: 'No saved addresses',
              subtitle: 'Add one to speed up checkout',
              trailing: const Icon(LucideIcons.plus, size: 18),
              onTap: () => showAddressForm(context),
            )
          : Column(
              children: [
                for (final (i, a) in addresses.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  _AddressTile(address: a, index: i),
                ],
              ],
            ),
    );
  }
}

class _AddressTile extends ConsumerWidget {
  const _AddressTile({required this.address, required this.index});

  final SavedAddress address;
  final int index;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await confirmAction(
      context,
      title: 'Delete address?',
      message: '${address.label.title} · ${address.singleLine}',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final notifier = ref.read(addressesProvider.notifier)..remove(address.id);
    showAppSnack(
      context,
      'Address deleted',
      icon: LucideIcons.trash2,
      actionLabel: 'UNDO',
      onAction: () => notifier.restore(address, index),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icon = switch (address.label) {
      AddressLabel.home => LucideIcons.house,
      AddressLabel.work => LucideIcons.briefcase,
      AddressLabel.other => LucideIcons.mapPin,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(address.label.title, style: context.text.titleSmall),
                    if (address.isDefault) const ProfileBadge('Default'),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(address.fullName, style: context.text.bodyMedium),
                Text(address.singleLine, style: context.text.bodySmall),
                Text(address.phone, style: context.text.bodySmall),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Address options',
            icon: const Icon(LucideIcons.ellipsisVertical, size: 20),
            onSelected: (v) {
              switch (v) {
                case 'edit':
                  showAddressForm(context, existing: address);
                case 'default':
                  ref.read(addressesProvider.notifier).setDefault(address.id);
                  showAppSnack(
                    context,
                    'Default address updated',
                    icon: LucideIcons.circleCheck,
                  );
                case 'delete':
                  _delete(context, ref);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              if (!address.isDefault)
                const PopupMenuItem(
                  value: 'default',
                  child: Text('Set as default'),
                ),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}

class _Settings extends ConsumerWidget {
  const _Settings();

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final ok = await confirmAction(
      context,
      title: 'Log out?',
      message:
          'You can sign back in any time. Your bag and wishlist stay '
          'on this device.',
      confirmLabel: 'Log Out',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    ref.read(authProvider.notifier).signOut();
    showAppSnack(context, 'You have been logged out', icon: LucideIcons.logOut);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ProfileSection(
      title: 'Settings',
      padded: false,
      child: Column(
        children: [
          ProfileTile(
            icon: context.isDark ? LucideIcons.moon : LucideIcons.sun,
            title: 'Dark mode',
            trailing: const ThemeToggle(asSwitch: true),
          ),
          const Divider(height: 1),
          ProfileTile(
            icon: LucideIcons.messageCircle,
            title: 'Help & Support',
            subtitle: 'Chat with Shop Assistant',
            trailing: const Icon(LucideIcons.chevronRight, size: 18),
            onTap: () => context.push(Routes.support),
          ),
          const Divider(height: 1),
          ProfileTile(
            icon: LucideIcons.logOut,
            title: 'Log Out',
            destructive: true,
            onTap: () => _logout(context, ref),
          ),
        ],
      ),
    );
  }
}
