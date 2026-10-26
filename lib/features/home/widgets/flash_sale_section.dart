import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../app/router/routes.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/product_carousel.dart';
import '../../../data/repositories/product_repository.dart';
import '../home_providers.dart';

class FlashSaleSection extends ConsumerWidget {
  const FlashSaleSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products =
        ref.watch(productRepositoryProvider).section(ProductSection.flashSale);

    return ProductCarousel(
      title: 'Flash Sale',
      subtitle: 'Up to 30% off · while stocks last',
      headerTrailing: const _Countdown(),
      products: products,
      showSoldProgress: true,
      onViewAll: () => context.push(Routes.section(ProductSection.flashSale)),
    );
  }
}

/// HH:MM:SS boxes driven by [flashSaleCountdownProvider].
class _Countdown extends ConsumerWidget {
  const _Countdown();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final left = ref.watch(flashSaleCountdownProvider);
    final c = context.colors;
    final parts = [
      twoDigits(left.inHours),
      twoDigits(left.inMinutes % 60),
      twoDigits(left.inSeconds % 60),
    ];

    Widget box(String v) => Container(
          constraints: const BoxConstraints(minWidth: 24),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          decoration: BoxDecoration(
            color: c.sale,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            v,
            textAlign: TextAlign.center,
            style: context.text.labelMedium?.copyWith(
              color: Colors.white,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        );

    Widget colon() => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Text(':', style: context.text.labelMedium),
        );

    return Semantics(
      label: 'Ends in ${parts.join(':')}',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.zap, size: 15, color: c.sale),
          const SizedBox(width: 4),
          box(parts[0]),
          colon(),
          box(parts[1]),
          colon(),
          box(parts[2]),
        ],
      ),
    );
  }
}
