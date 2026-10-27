import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/shared_prefs_provider.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String q) => state = q;
  void clear() => state = '';
}

final searchResultsProvider = Provider<List<Product>>((ref) {
  final query = ref.watch(searchQueryProvider);
  return ref.watch(productRepositoryProvider).search(query);
});

final recentSearchesProvider =
    NotifierProvider<RecentSearchesNotifier, List<String>>(
      RecentSearchesNotifier.new,
    );

class RecentSearchesNotifier extends Notifier<List<String>> {
  static const _max = 8;

  @override
  List<String> build() =>
      ref.read(sharedPrefsProvider).getStringList(PrefKeys.recentSearches) ??
      const ['linen shirt', 'saree', 'oud attar'];

  void add(String term) {
    final t = term.trim();
    if (t.isEmpty) return;
    state = [
      t,
      ...state.where((s) => s.toLowerCase() != t.toLowerCase()),
    ].take(_max).toList();
    _persist();
  }

  void remove(String term) {
    state = state.where((s) => s != term).toList();
    _persist();
  }

  void clear() {
    state = const [];
    _persist();
  }

  void _persist() => ref
      .read(sharedPrefsProvider)
      .setStringList(PrefKeys.recentSearches, state);
}

const popularSearches = [
  'Oversized tee',
  'Jamdani',
  'Denim',
  'Gift set',
  'Backpack',
  'Polo',
  'Running shoes',
  'Cushion',
];
