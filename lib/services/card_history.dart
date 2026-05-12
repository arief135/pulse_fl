import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/card_data.dart';

/// Most-recent-first list of cards the user has scanned.
///
/// For v1 we keep this in memory. The Hive dependency is already in
/// pubspec so persistence is a one-day swap when needed.
class CardHistoryNotifier extends Notifier<List<CardData>> {
  static const int _maxEntries = 20;

  @override
  List<CardData> build() => const [];

  void add(CardData card) {
    final filtered = state.where((c) => c.id != card.id).toList();
    state = [card, ...filtered].take(_maxEntries).toList();
  }

  void remove(String id) {
    state = state.where((c) => c.id != id).toList();
  }

  void clear() => state = const [];
}

final cardHistoryProvider =
    NotifierProvider<CardHistoryNotifier, List<CardData>>(
        CardHistoryNotifier.new);
