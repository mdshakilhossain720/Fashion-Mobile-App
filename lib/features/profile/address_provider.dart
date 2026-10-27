import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/shared_prefs_provider.dart';
import '../../data/models/address.dart';

/// Address book persisted on-device. Exactly one address is the default
/// whenever the list is non-empty.
final addressesProvider =
    NotifierProvider<AddressesNotifier, List<SavedAddress>>(
      AddressesNotifier.new,
    );

final defaultAddressProvider = Provider<SavedAddress?>((ref) {
  for (final a in ref.watch(addressesProvider)) {
    if (a.isDefault) return a;
  }
  return null;
});

class AddressesNotifier extends Notifier<List<SavedAddress>> {
  @override
  List<SavedAddress> build() {
    final raw = ref.read(sharedPrefsProvider).getString(PrefKeys.addresses);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List)
          .cast<Map<String, dynamic>>()
          .map(SavedAddress.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  String newId() => 'addr-${DateTime.now().microsecondsSinceEpoch}';

  /// Inserts or replaces [address] by id, simulating a save round-trip.
  Future<void> save(SavedAddress address) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final exists = state.any((a) => a.id == address.id);
    var next = exists
        ? [for (final a in state) a.id == address.id ? address : a]
        : [...state, address];
    // The first address, or one explicitly marked, becomes the default.
    final makeDefault = address.isDefault || next.length == 1;
    next = _withDefault(next, makeDefault ? address.id : null);
    _commit(next);
  }

  void remove(String id) =>
      _commit(_withDefault(state.where((a) => a.id != id).toList(), null));

  /// Re-inserts a removed address (used by "Undo").
  void restore(SavedAddress address, int index) {
    final next = [...state]..insert(index.clamp(0, state.length), address);
    _commit(_withDefault(next, address.isDefault ? address.id : null));
  }

  void setDefault(String id) => _commit(_withDefault(state, id));

  /// Marks [id] as default, or keeps the current one; falls back to the
  /// first address so the invariant holds after removals.
  List<SavedAddress> _withDefault(List<SavedAddress> list, String? id) {
    if (list.isEmpty) return const [];
    final target =
        id ??
        list.where((a) => a.isDefault).map((a) => a.id).firstOrNull ??
        list.first.id;
    return [for (final a in list) a.copyWith(isDefault: a.id == target)];
  }

  void _commit(List<SavedAddress> next) {
    state = next;
    ref
        .read(sharedPrefsProvider)
        .setString(
          PrefKeys.addresses,
          jsonEncode(next.map((a) => a.toJson()).toList()),
        );
  }
}
