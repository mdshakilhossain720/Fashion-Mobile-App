import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/category.dart';
import '../../data/repositories/product_repository.dart';
import '../../features/auth/auth_provider.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/categories/categories_screen.dart';
import '../../features/checkout/checkout_screen.dart';
import '../../features/checkout/order_confirmation_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/orders/order_details_screen.dart';
import '../../features/orders/order_history_screen.dart';
import '../../features/products/product_details_screen.dart';
import '../../features/products/product_listing_screen.dart';
import '../../features/products/providers/product_listing_provider.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/shell/main_shell.dart';
import '../../features/shell/not_found_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/support/support_chat_screen.dart';
import '../../features/wishlist/wishlist_screen.dart';
import 'routes.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Sends signed-out visitors to the Profile tab, which offers sign-in.
GoRouterRedirect _requireSignIn(Ref ref) =>
    (_, _) => ref.read(authProvider) == null ? Routes.profile : null;

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.splash,
    errorBuilder: (_, state) => NotFoundScreen(path: state.uri.toString()),
    routes: [
      GoRoute(
        path: Routes.splash,
        pageBuilder: (_, s) =>
            NoTransitionPage(key: s.pageKey, child: const SplashScreen()),
      ),
      StatefulShellRoute.indexedStack(
        // Fade in so the hand-off from the splash feels continuous.
        pageBuilder: (_, s, shell) => CustomTransitionPage(
          key: s.pageKey,
          transitionDuration: const Duration(milliseconds: 500),
          transitionsBuilder: (_, animation, _, child) => FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          ),
          child: MainShell(navigationShell: shell),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.categories,
                builder: (_, _) => const CategoriesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.wishlist,
                builder: (_, _) => const WishlistScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.cart,
                builder: (_, _) => const CartScreen(),
                routes: [
                  GoRoute(
                    path: 'checkout',
                    parentNavigatorKey: _rootKey,
                    builder: (_, _) => const CheckoutScreen(),
                  ),
                  GoRoute(
                    path: 'success/:orderId',
                    parentNavigatorKey: _rootKey,
                    pageBuilder: (_, s) => CustomTransitionPage(
                      key: s.pageKey,
                      transitionDuration: const Duration(milliseconds: 400),
                      transitionsBuilder: (_, animation, _, child) =>
                          FadeTransition(opacity: animation, child: child),
                      child: OrderConfirmationScreen(
                        orderId: s.pathParameters['orderId']!,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (_, _) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: _rootKey,
                    redirect: _requireSignIn(ref),
                    builder: (_, _) => const EditProfileScreen(),
                  ),
                  GoRoute(
                    path: 'orders',
                    parentNavigatorKey: _rootKey,
                    builder: (_, _) => const OrderHistoryScreen(),
                    routes: [
                      GoRoute(
                        path: ':id',
                        parentNavigatorKey: _rootKey,
                        builder: (_, s) => OrderDetailsScreen(
                          orderId: s.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // Full-screen routes pushed above the tab bar.
      GoRoute(
        path: Routes.shop,
        builder: (_, s) {
          final name = s.uri.queryParameters['section'];
          final section = ProductSection.values.firstWhere(
            (e) => e.name == name,
            orElse: () => ProductSection.all,
          );
          return ProductListingScreen(scope: ListingScope.section(section));
        },
      ),
      GoRoute(
        path: '/collection/:id',
        builder: (_, s) {
          final id = CategoryId.values.where(
            (c) => c.name == s.pathParameters['id'],
          );
          if (id.isEmpty) return NotFoundScreen(path: s.uri.toString());
          return ProductListingScreen(scope: ListingScope.category(id.first));
        },
      ),
      GoRoute(
        path: '/product/:id',
        builder: (_, s) =>
            ProductDetailsScreen(productId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.support,
        builder: (_, _) => const SupportChatScreen(),
      ),
      GoRoute(
        path: Routes.search,
        builder: (_, s) =>
            SearchScreen(initialQuery: s.uri.queryParameters['q']),
      ),
      // GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      // GoRoute(path: Routes.signup, builder: (_, _) => const SignUpScreen()),
      // GoRoute(
      //   path: Routes.blog,
      //   builder: (_, _) => const BlogListScreen(),
      //   routes: [
      //     GoRoute(
      //       path: ':id',
      //       builder: (_, s) => BlogDetailsScreen(postId: s.pathParameters['id']!),
      //     ),
      //   ],
      // ),
      // GoRoute(path: Routes.contact, builder: (_, _) => const ContactScreen()),
      // GoRoute(path: Routes.faq, builder: (_, _) => const FaqScreen()),
      // GoRoute(path: Routes.about, builder: (_, _) => const AboutScreen()),
      // GoRoute(
      //   path: Routes.notifications,
      //   builder: (_, _) => const NotificationsScreen(),
      // ),
    ],
  );
});
