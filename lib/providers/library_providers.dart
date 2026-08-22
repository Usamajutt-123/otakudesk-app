import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/library_item.dart';
import '../services/local_store.dart';

/// Theme preference persisted locally. Values:
///  - 'auto'   → follow the admin-configured default theme (from /api/v1/app)
///  - 'system' → follow the device theme
///  - 'dark' / 'light'
class ThemePreferenceNotifier extends Notifier<String> {
  @override
  String build() => LocalStore.instance.themeMode;

  void set(String value) {
    state = value;
    LocalStore.instance.setThemeMode(value);
  }
}

final themePreferenceProvider =
    NotifierProvider<ThemePreferenceNotifier, String>(ThemePreferenceNotifier.new);

class FavoritesNotifier extends Notifier<List<LibraryItem>> {
  @override
  List<LibraryItem> build() => LocalStore.instance.getFavorites();

  bool contains(String type, String slug) =>
      state.any((e) => e.type == type && e.slug == slug);

  void toggle(LibraryItem item) {
    final exists = contains(item.type, item.slug);
    if (exists) {
      state = state.where((e) => !(e.type == item.type && e.slug == item.slug)).toList();
    } else {
      state = [item, ...state];
    }
    LocalStore.instance.setFavorites(state);
  }

  void remove(LibraryItem item) {
    state = state.where((e) => !(e.type == item.type && e.slug == item.slug)).toList();
    LocalStore.instance.setFavorites(state);
  }

  void clear() {
    state = const [];
    LocalStore.instance.setFavorites(state);
  }
}

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, List<LibraryItem>>(FavoritesNotifier.new);

class HistoryNotifier extends Notifier<List<LibraryItem>> {
  static const int _maxEntries = 100;

  @override
  List<LibraryItem> build() => LocalStore.instance.getHistory();

  void add(LibraryItem item) {
    final without = state.where((e) => !(e.type == item.type && e.slug == item.slug)).toList();
    state = [item, ...without].take(_maxEntries).toList();
    LocalStore.instance.setHistory(state);
  }

  void remove(LibraryItem item) {
    state = state.where((e) => !(e.type == item.type && e.slug == item.slug)).toList();
    LocalStore.instance.setHistory(state);
  }

  void clear() {
    state = const [];
    LocalStore.instance.setHistory(state);
  }
}

final historyProvider =
    NotifierProvider<HistoryNotifier, List<LibraryItem>>(HistoryNotifier.new);
