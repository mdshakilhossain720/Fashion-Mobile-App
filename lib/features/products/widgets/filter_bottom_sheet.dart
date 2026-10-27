import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/context_ext.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/selectors.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';
import '../providers/product_listing_provider.dart';

Future<void> showFilterBottomSheet(BuildContext context, ListingScope scope) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (_) => FilterBottomSheet(scope: scope),
  );
}

/// Edits a local draft and commits it on Apply, showing a live result count.
class FilterBottomSheet extends ConsumerStatefulWidget {
  const FilterBottomSheet({super.key, required this.scope});

  final ListingScope scope;

  @override
  ConsumerState<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends ConsumerState<FilterBottomSheet> {
  late ProductFilter _draft = ref.read(productFilterProvider(widget.scope));

  static const _ratings = [0.0, 4.0, 4.5, 4.8];

  void _set(ProductFilter f) => setState(() => _draft = f);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final source = ref.watch(scopeProductsProvider(widget.scope));
    final repo = ref.watch(productRepositoryProvider);
    final resultCount = repo.apply(source, _draft).length;

    // Offer only the variants that exist in this listing.
    final sizes = <String>{for (final p in source) ...p.availableSizes}
        .toList();
    final colors = <String, ProductColor>{
      for (final p in source)
        for (final col in p.availableColors) col.name: col,
    }.values.toList();

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: context.screenSize.height * 0.86),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              0,
              AppSpacing.sm,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text('Filters', style: context.text.headlineSmall),
                ),
                TextButton(
                  onPressed: () => _set(
                    ProductFilter(
                      query: _draft.query,
                      categories: _draft.categories,
                      types: _draft.types,
                      sort: _draft.sort,
                    ),
                  ),
                  child: const Text('Reset'),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              children: [
                _Title(
                  'Price range',
                  trailing:
                      '${formatBdt(_draft.minPrice)} – '
                      '${formatBdt(_draft.maxPrice)}'
                      '${_draft.maxPrice == ProductFilter.maxPriceBound ? '+' : ''}',
                ),
                RangeSlider(
                  values: RangeValues(
                    _draft.minPrice.toDouble(),
                    _draft.maxPrice.toDouble(),
                  ),
                  min: 0,
                  max: ProductFilter.maxPriceBound.toDouble(),
                  divisions: ProductFilter.maxPriceBound ~/ 100,
                  onChanged: (v) => _set(
                    _draft.copyWith(
                      minPrice: v.start.round(),
                      maxPrice: v.end.round(),
                    ),
                  ),
                ),
                if (sizes.isNotEmpty) ...[
                  const _Title('Size'),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final s in sizes)
                        SelectChip(
                          label: s,
                          selected: _draft.sizes.contains(s),
                          onTap: () => _set(
                            _draft.copyWith(sizes: _toggle(_draft.sizes, s)),
                          ),
                        ),
                    ],
                  ),
                ],
                if (colors.isNotEmpty) ...[
                  const _Title('Colour'),
                  Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: [
                      for (final col in colors)
                        ColorSwatchOption(
                          color: col,
                          selected: _draft.colors.contains(col.name),
                          onTap: () => _set(
                            _draft.copyWith(
                              colors: _toggle(_draft.colors, col.name),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                const _Title('Rating'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final r in _ratings)
                      SelectChip(
                        label: r == 0 ? 'Any' : '★ ${r.toStringAsFixed(1)}+',
                        selected: _draft.minRating == r,
                        onTap: () => _set(_draft.copyWith(minRating: r)),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: c.border)),
            ),
            child: SafeArea(
              top: false,
              child: CustomPrimaryButton(
                label: resultCount == 0
                    ? 'No matching products'
                    : 'Show $resultCount result${resultCount == 1 ? '' : 's'}',
                onPressed: resultCount == 0
                    ? null
                    : () {
                        ref
                            .read(productFilterProvider(widget.scope).notifier)
                            .applySheet(_draft);
                        Navigator.of(context).pop();
                      },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Set<String> _toggle(Set<String> set, String v) =>
      set.contains(v) ? ({...set}..remove(v)) : {...set, v};
}

class _Title extends StatelessWidget {
  const _Title(this.text, {this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl, bottom: AppSpacing.md),
      child: Row(
        children: [
          Expanded(child: Text(text, style: context.text.titleMedium)),
          if (trailing != null) Text(trailing!, style: context.text.bodySmall),
        ],
      ),
    );
  }
}
