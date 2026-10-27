import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_theme.dart';
import '../../core/utils/context_ext.dart';
import '../../core/utils/feedback.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/price_label.dart';
import '../../core/widgets/product_carousel.dart';
import '../../core/widgets/quantity_selector.dart';
import '../../core/widgets/rating_widget.dart';
import '../../core/widgets/selectors.dart';
import '../../core/widgets/wishlist_button.dart';
import '../../data/mock/mock_content.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import '../../core/widgets/animated_count_badge.dart';
import '../cart/cart_provider.dart';
import '../cart/widgets/cart_widgets.dart';
import '../home/widgets/editorial_sections.dart';
import '../shell/not_found_screen.dart';
import 'providers/product_selection_provider.dart';

class ProductDetailsScreen extends ConsumerWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(productRepositoryProvider);
    final product = repo.byId(productId);
    if (product == null) return NotFoundScreen(path: 'product $productId');

    final category = repo.category(product.category);
    final related = repo.related(product);

    return Scaffold(
      bottomNavigationBar: _PurchaseBar(product: product),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _Gallery(product: product)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.xl,
                AppSpacing.page,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => context.push(Routes.collection(category.id)),
                    child: Text(
                      '${category.name.toUpperCase()}  ·  ${product.type.toUpperCase()}',
                      style: context.text.labelSmall?.copyWith(
                        color: context.colors.accent,
                        letterSpacing: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(product.name, style: context.text.headlineMedium),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      RatingStars(rating: product.rating, size: 16),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '${product.rating}  ·  ${product.reviewCount} reviews',
                        style: context.text.bodySmall,
                      ),
                      const Spacer(),
                      _StockPill(product: product),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: PriceLabel(
                          price: product.price,
                          originalPrice: product.originalPrice,
                          size: PriceSize.large,
                        ),
                      ),
                      if (product.isDiscounted) ...[
                        const SizedBox(width: AppSpacing.md),
                        DiscountBadge(
                          percent: product.discountPercentage,
                          large: true,
                        ),
                      ],
                    ],
                  ),
                  if (product.isDiscounted) ...[
                    const SizedBox(height: 4),
                    Text(
                      'You save ${formatBdt(product.originalPrice! - product.price)}',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const _Divider(),
                  _VariantSelectors(product: product),
                  const _Divider(),
                  _Description(product: product),
                  const SizedBox(height: AppSpacing.xl),
                  const _DeliveryInfo(),
                  const _Divider(),
                  _ReviewsBlock(product: product),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
          if (related.isNotEmpty)
            SliverToBoxAdapter(
              child: ProductCarousel(
                title: 'You May Also Like',
                products: related,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
    child: Divider(),
  );
}

// ---------------------------------------------------------------------------
// Gallery

class _Gallery extends ConsumerStatefulWidget {
  const _Gallery({required this.product});

  final Product product;

  @override
  ConsumerState<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends ConsumerState<_Gallery> {
  final _page = PageController();

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _goTo(int i) => _page.animateToPage(
    i,
    duration: AppDurations.medium,
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final images = p.images;
    final selection = ref.watch(productSelectionProvider(p.id));
    final notifier = ref.read(productSelectionProvider(p.id).notifier);
    final width = context.screenSize.width;
    final height = (width * 1.18).clamp(380.0, 620.0);
    final top = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        SizedBox(
          height: height,
          child: Stack(
            children: [
              PageView.builder(
                controller: _page,
                itemCount: images.length,
                onPageChanged: notifier.selectImage,
                itemBuilder: (_, i) => AppNetworkImage(images[i]),
              ),
              Positioned(
                top: top + AppSpacing.sm,
                left: AppSpacing.page,
                right: AppSpacing.page,
                child: Row(
                  children: [
                    CircleIconButton(
                      icon: LucideIcons.arrowLeft,
                      tooltip: 'Back',
                      elevated: true,
                      background: context.colors.surfaceElevated,
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go(Routes.home),
                    ),
                    const Spacer(),
                    const _BagButton(),
                    const SizedBox(width: AppSpacing.sm),
                    CircleIconButton(
                      icon: LucideIcons.share2,
                      tooltip: 'Share',
                      elevated: true,
                      background: context.colors.surfaceElevated,
                      onPressed: () => showAppSnack(
                        context,
                        'Share link copied (demo)',
                        icon: LucideIcons.link,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    WishlistButton(product: p, size: 40),
                  ],
                ),
              ),
              Positioned(
                left: AppSpacing.page,
                bottom: AppSpacing.lg,
                child: ProductBadgeTag(product: p),
              ),
              if (images.length > 1)
                Positioned(
                  right: AppSpacing.page,
                  bottom: AppSpacing.lg,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: AppRadius.chip,
                    ),
                    child: Text(
                      '${selection.imageIndex + 1} / ${images.length}',
                      style: context.text.labelSmall?.copyWith(
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: AppSpacing.pagePadding,
              itemCount: images.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (_, i) {
                final selected = selection.imageIndex == i;
                return GestureDetector(
                  onTap: () => _goTo(i),
                  child: AnimatedContainer(
                    duration: AppDurations.fast,
                    width: 58,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(
                        color: selected
                            ? context.colors.textPrimary
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: AnimatedOpacity(
                      duration: AppDurations.fast,
                      opacity: selected ? 1 : 0.6,
                      child: AppNetworkImage(
                        images[i],
                        compactFallback: true,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _StockPill extends StatelessWidget {
  const _StockPill({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = product.stock == 0
        ? c.sale
        : product.isLowStock
        ? const Color(0xFFD08A2C)
        : c.success;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          product.stockLabel,
          style: context.text.labelMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Variants

class _VariantSelectors extends ConsumerWidget {
  const _VariantSelectors({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(productSelectionProvider(product.id));
    final n = ref.read(productSelectionProvider(product.id).notifier);
    final colorName =
        s.colorName ??
        (product.availableColors.isEmpty
            ? null
            : product.availableColors.first.name);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (product.availableColors.isNotEmpty) ...[
          _Label('Colour', value: colorName),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              for (final col in product.availableColors)
                ColorSwatchOption(
                  color: col,
                  showLabel: false,
                  selected: col.name == colorName,
                  onTap: () => n.selectColor(col.name),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
        if (product.availableSizes.isNotEmpty) ...[
          Row(
            children: [
              Expanded(child: _Label('Size', value: s.size)),
              TextButton.icon(
                onPressed: () => _showSizeGuide(context),
                icon: const Icon(LucideIcons.ruler, size: 15),
                label: Text('Size Guide', style: context.text.labelMedium),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final size in product.availableSizes)
                SelectChip(
                  label: size,
                  selected: s.size == size,
                  error: s.showSizeError,
                  onTap: () => n.selectSize(size),
                ),
            ],
          ),
          AnimatedSize(
            duration: AppDurations.fast,
            child: s.showSizeError
                ? Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      'Please select a size',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.sale,
                      ),
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
        Row(
          children: [
            const Expanded(child: _Label('Quantity')),
            QuantitySelector(quantity: s.quantity, onChanged: n.setQuantity),
          ],
        ),
      ],
    );
  }

  void _showSizeGuide(BuildContext context) {
    const rows = [
      ('S', '36–38', '28–30'),
      ('M', '38–40', '30–32'),
      ('L', '40–42', '32–34'),
      ('XL', '42–44', '34–36'),
      ('XXL', '44–46', '36–38'),
    ];
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            0,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Size Guide', style: context.text.headlineSmall),
              const SizedBox(height: 4),
              Text('Measurements in inches', style: context.text.bodySmall),
              const SizedBox(height: AppSpacing.lg),
              Table(
                border: TableBorder(
                  horizontalInside: BorderSide(color: context.colors.border),
                ),
                children: [
                  for (final r in [('Size', 'Chest', 'Waist'), ...rows])
                    TableRow(
                      children: [
                        for (final cell in [r.$1, r.$2, r.$3])
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              cell,
                              style: r.$1 == 'Size'
                                  ? context.text.labelMedium
                                  : context.text.bodyMedium,
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.title, {this.value});

  final String title;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: title,
        style: context.text.titleSmall,
        children: [
          if (value != null)
            TextSpan(
              text: '  ·  $value',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Description, delivery, reviews

class _Description extends StatefulWidget {
  const _Description({required this.product});

  final Product product;

  @override
  State<_Description> createState() => _DescriptionState();
}

class _DescriptionState extends State<_Description> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Description', style: context.text.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        AnimatedSize(
          duration: AppDurations.medium,
          alignment: Alignment.topCenter,
          child: Text(
            p.description,
            maxLines: _expanded ? null : 3,
            overflow: _expanded ? TextOverflow.visible : TextOverflow.fade,
            style: context.text.bodyMedium?.copyWith(color: c.textSecondary),
          ),
        ),
        if (_expanded && p.highlights.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          for (final h in p.highlights)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(LucideIcons.check, size: 15, color: c.accent),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(h, style: context.text.bodyMedium)),
                ],
              ),
            ),
        ],
        TextButton(
          onPressed: () => setState(() => _expanded = !_expanded),
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          child: Text(
            _expanded ? 'Show less' : 'Read more',
            style: context.text.labelMedium?.copyWith(
              decoration: TextDecoration.underline,
              decorationColor: c.accent,
              decorationThickness: 2,
            ),
          ),
        ),
      ],
    );
  }
}

class _DeliveryInfo extends StatelessWidget {
  const _DeliveryInfo();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    const items = [
      (
        LucideIcons.truck,
        'Delivery in Dhaka',
        '1–2 days · Outside Dhaka 3–5 days',
      ),
      (LucideIcons.banknote, 'Cash on Delivery', 'Available nationwide'),
      (LucideIcons.rotateCcw, '7-day easy returns', 'Unworn items with tags'),
      (LucideIcons.badgeCheck, '100% authentic', 'Quality checked by NOVA'),
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: c.surface, borderRadius: AppRadius.card),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            Row(
              children: [
                Icon(items[i].$1, size: 20, color: c.accent),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(items[i].$2, style: context.text.titleSmall),
                      Text(items[i].$3, style: context.text.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            if (i < items.length - 1) const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _ReviewsBlock extends StatelessWidget {
  const _ReviewsBlock({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Fictional distribution derived from the product's rating.
    final five = ((product.rating - 4) * 100).clamp(40, 90).round();
    final dist = [five, (90 - five).clamp(8, 40), 6, 2, 1];
    final total = dist.reduce((a, b) => a + b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Customer Reviews', style: context.text.titleMedium),
            ),
            TextButton(
              onPressed: () => showAppSnack(
                context,
                'Reviews are read-only in this demo',
                icon: LucideIcons.pencil,
              ),
              child: Text('Write a review', style: context.text.labelMedium),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Column(
              children: [
                Text(
                  product.rating.toStringAsFixed(1),
                  style: AppTheme.display(context.text.displaySmall),
                ),
                RatingStars(rating: product.rating, size: 14),
                const SizedBox(height: 4),
                Text(
                  '${product.reviewCount} reviews',
                  style: context.text.bodySmall,
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.xl),
            Expanded(
              child: Column(
                children: [
                  for (var i = 0; i < 5; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 14,
                            child: Text(
                              '${5 - i}',
                              style: context.text.bodySmall,
                            ),
                          ),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: AppRadius.chip,
                              child: LinearProgressIndicator(
                                value: dist[i] / total,
                                minHeight: 5,
                                color: c.star,
                                backgroundColor: c.border,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final r in mockReviews.take(2))
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: ReviewCard(review: r, expanded: true),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Sticky purchase bar

/// Bag shortcut with a live count, since the tab bar is hidden here.
class _BagButton extends ConsumerWidget {
  const _BagButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AnimatedCountBadge(
      count: ref.watch(cartCountProvider),
      offset: const Offset(2, -2),
      child: CircleIconButton(
        icon: LucideIcons.shoppingBag,
        tooltip: 'My Bag',
        elevated: true,
        background: context.colors.surfaceElevated,
        onPressed: () => context.go(Routes.cart),
      ),
    );
  }
}

class _PurchaseBar extends ConsumerStatefulWidget {
  const _PurchaseBar({required this.product});

  final Product product;

  @override
  ConsumerState<_PurchaseBar> createState() => _PurchaseBarState();
}

class _PurchaseBarState extends ConsumerState<_PurchaseBar> {
  /// Briefly true after adding, to show the "Added" button state.
  bool _added = false;
  Timer? _reset;

  Product get product => widget.product;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  /// Returns false (and flags the UI) when a required size is missing.
  bool _validate() {
    final s = ref.read(productSelectionProvider(product.id));
    if (product.availableSizes.isNotEmpty && s.size == null) {
      ref.read(productSelectionProvider(product.id).notifier).flagMissingSize();
      showAppSnack(
        context,
        'Please select a size first',
        icon: LucideIcons.ruler,
      );
      return false;
    }
    return true;
  }

  void _add() {
    if (!_validate()) return;
    final s = ref.read(productSelectionProvider(product.id));
    final colorName =
        s.colorName ??
        (product.availableColors.isEmpty
            ? null
            : product.availableColors.first.name);
    ref
        .read(cartProvider.notifier)
        .add(product, quantity: s.quantity, size: s.size, colorName: colorName);
    HapticFeedback.mediumImpact();
    setState(() => _added = true);
    _reset?.cancel();
    _reset = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _added = false);
    });
    showAddedToBagSheet(
      context,
      product: product,
      quantity: s.quantity,
      size: s.size,
      colorName: colorName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final qty = ref.watch(
      productSelectionProvider(product.id).select((s) => s.quantity),
    );
    final soldOut = product.stock == 0;

    return Container(
      decoration: BoxDecoration(
        color: c.background,
        border: Border(top: BorderSide(color: c.border)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.md,
        AppSpacing.page,
        AppSpacing.md,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total', style: context.text.bodySmall),
                AnimatedSwitcher(
                  duration: AppDurations.fast,
                  child: Text(
                    formatBdt(product.price * qty),
                    key: ValueKey(qty),
                    style: context.text.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: _AddToBagButton(
                added: _added,
                onPressed: soldOut ? null : _add,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: CustomPrimaryButton(
                label: soldOut ? 'Sold Out' : 'Buy Now',
                onPressed: soldOut
                    ? null
                    : () {
                        if (!_validate()) return;
                        final s = ref.read(
                          productSelectionProvider(product.id),
                        );
                        ref
                            .read(cartProvider.notifier)
                            .add(
                              product,
                              quantity: s.quantity,
                              size: s.size,
                              colorName: s.colorName,
                            );
                        // Demo flow: straight to the checkout UI.
                        context.push(Routes.checkout);
                      },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Outlined "Add to Cart" that briefly turns into a filled "Added" state.
class _AddToBagButton extends StatefulWidget {
  const _AddToBagButton({required this.added, required this.onPressed});

  final bool added;
  final VoidCallback? onPressed;

  @override
  State<_AddToBagButton> createState() => _AddToBagButtonState();
}

class _AddToBagButtonState extends State<_AddToBagButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final added = widget.added;
    final enabled = widget.onPressed != null;
    final fg = added
        ? Colors.white
        : enabled
        ? c.textPrimary
        : c.textSecondary;

    return AnimatedScale(
      scale: _pressed ? 0.96 : 1,
      duration: AppDurations.fast,
      child: AnimatedContainer(
        duration: AppDurations.medium,
        curve: Curves.easeOutCubic,
        height: 52,
        decoration: BoxDecoration(
          color: added ? c.success : Colors.transparent,
          borderRadius: AppRadius.field,
          border: Border.all(
            color: added
                ? c.success
                : enabled
                ? c.textPrimary.withValues(alpha: 0.85)
                : c.border,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: AppRadius.field,
            onTap: widget.onPressed,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: AnimatedSwitcher(
              duration: AppDurations.medium,
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: ScaleTransition(scale: a, child: child),
              ),
              child: Row(
                key: ValueKey(added),
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    added ? LucideIcons.check : LucideIcons.shoppingBag,
                    size: 18,
                    color: fg,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      added ? 'Added' : 'Add to Cart',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelLarge?.copyWith(color: fg),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
