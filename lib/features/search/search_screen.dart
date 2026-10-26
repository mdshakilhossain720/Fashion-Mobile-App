import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../app/router/routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/utils/context_ext.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/custom_search_bar.dart';
import '../../core/widgets/empty_state_widget.dart';
import '../../core/widgets/product_grid.dart';
import '../../data/repositories/product_repository.dart';
import 'search_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final _controller = TextEditingController(
    text: widget.initialQuery ?? ref.read(searchQueryProvider),
  );

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null) {
      Future.microtask(
        () => ref.read(searchQueryProvider.notifier).set(widget.initialQuery!),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String term) {
    _controller.value = TextEditingValue(
      text: term,
      selection: TextSelection.collapsed(offset: term.length),
    );
    ref.read(searchQueryProvider.notifier).set(term);
    ref.read(recentSearchesProvider.notifier).add(term);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final results = ref.watch(searchResultsProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: AppSpacing.page),
          child: Hero(
            tag: 'search-bar',
            child: Material(
              type: MaterialType.transparency,
              child: CustomSearchBar(
                controller: _controller,
                autofocus: widget.initialQuery == null && query.isEmpty,
                onChanged: ref.read(searchQueryProvider.notifier).set,
                onSubmitted: _search,
                onClear: () {
                  _controller.clear();
                  ref.read(searchQueryProvider.notifier).clear();
                },
              ),
            ),
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: AppDurations.fast,
        child: query.trim().isEmpty
            ? _Suggestions(key: const ValueKey('suggest'), onPick: _search)
            : results.isEmpty
                ? EmptyStateWidget(
                    key: const ValueKey('empty'),
                    icon: LucideIcons.searchX,
                    title: 'No results for “$query”',
                    message:
                        'Check the spelling or try something broader like '
                        '“shirt”, “saree” or “attar”.',
                    actionLabel: 'Browse Shop All',
                    onAction: () => context.push(Routes.shop),
                  )
                : CustomScrollView(
                    key: const ValueKey('results'),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          AppSpacing.md,
                          AppSpacing.page,
                          AppSpacing.md,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: Text(
                            '${results.length} result${results.length == 1 ? '' : 's'} for “$query”',
                            style: context.text.bodySmall,
                          ),
                        ),
                      ),
                      SliverProductGrid(products: results),
                      const SliverToBoxAdapter(
                        child: SizedBox(height: AppSpacing.xxl),
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _Suggestions extends ConsumerWidget {
  const _Suggestions({super.key, required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentSearchesProvider);
    final repo = ref.watch(productRepositoryProvider);
    final c = context.colors;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.lg,
        AppSpacing.page,
        AppSpacing.xxl,
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (recent.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: Text('Recent searches', style: context.text.titleMedium),
              ),
              TextButton(
                onPressed: ref.read(recentSearchesProvider.notifier).clear,
                child: Text('Clear all',
                    style: context.text.labelMedium
                        ?.copyWith(color: c.textSecondary)),
              ),
            ],
          ),
          for (final term in recent)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: Icon(LucideIcons.history, size: 18, color: c.textSecondary),
              title: Text(term, style: context.text.bodyLarge),
              trailing: IconButton(
                tooltip: 'Remove',
                icon: const Icon(LucideIcons.x, size: 16),
                onPressed: () =>
                    ref.read(recentSearchesProvider.notifier).remove(term),
              ),
              onTap: () => onPick(term),
            ),
          const SizedBox(height: AppSpacing.xl),
        ],
        Text('Popular right now', style: context.text.titleMedium),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final term in popularSearches)
              ActionChip(
                avatar: Icon(LucideIcons.trendingUp, size: 14, color: c.accent),
                label: Text(term),
                onPressed: () => onPick(term),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text('Browse categories', style: context.text.titleMedium),
        const SizedBox(height: AppSpacing.md),
        for (final cat in repo.categories)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: SizedBox.square(
                dimension: 44,
                child: AppNetworkImage(cat.imageUrl, compactFallback: true),
              ),
            ),
            title: Text(cat.name, style: context.text.titleSmall),
            subtitle: Text(cat.tagline, style: context.text.bodySmall),
            trailing: const Icon(LucideIcons.chevronRight, size: 18),
            onTap: () => context.push(Routes.collection(cat.id)),
          ),
      ],
    );
  }
}
