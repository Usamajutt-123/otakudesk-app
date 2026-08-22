import 'package:flutter/foundation.dart';

import '../models/catalog.dart';

/// A small, reusable paginated-list controller (no Riverpod dependency, so it
/// works cleanly inside StatefulWidgets). Drives infinite scroll + pull-to-
/// refresh for the browse / genre / studio / search-result lists.
class PagedListController<T> extends ChangeNotifier {
  PagedListController(this._fetch);

  final Future<PagedResult<T>> Function(int page) _fetch;

  final List<T> items = <T>[];
  int _page = 0;
  int _pages = 1;

  bool _loading = false;
  bool _loadingMore = false;
  String? _error;
  bool _disposed = false;

  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  String? get error => _error;
  bool get hasMore => _page < _pages;
  bool get isEmpty => items.isEmpty && !_loading;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> refresh() async {
    _loading = true;
    _error = null;
    _notify();
    try {
      final result = await _fetch(1);
      items
        ..clear()
        ..addAll(result.items);
      _page = result.page;
      _pages = result.pages;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      _notify();
    }
  }

  Future<void> loadNext() async {
    if (_loadingMore || !hasMore || _disposed) return;
    _loadingMore = true;
    _notify();
    try {
      final result = await _fetch(_page + 1);
      items.addAll(result.items);
      _page = result.page;
      _pages = result.pages;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loadingMore = false;
      _notify();
    }
  }
}

/// Immutable query used to key the browse lists.
class AnimeQuery {
  final String? sort;
  final String? type;
  final String? status;
  final String? genre;
  final String? studio;
  final int? year;
  final String? season;
  final String? q;
  final String? dub;

  const AnimeQuery({
    this.sort,
    this.type,
    this.status,
    this.genre,
    this.studio,
    this.year,
    this.season,
    this.q,
    this.dub,
  });

  @override
  bool operator ==(Object other) =>
      other is AnimeQuery &&
      other.sort == sort &&
      other.type == type &&
      other.status == status &&
      other.genre == genre &&
      other.studio == studio &&
      other.year == year &&
      other.season == season &&
      other.q == q &&
      other.dub == dub;

  @override
  int get hashCode => Object.hash(sort, type, status, genre, studio, year, season, q, dub);
}

class MangaQuery {
  final String? sort;
  final String? type;
  final String? status;
  final String? genre;
  final int? year;
  final String? q;

  const MangaQuery({this.sort, this.type, this.status, this.genre, this.year, this.q});

  @override
  bool operator ==(Object other) =>
      other is MangaQuery &&
      other.sort == sort &&
      other.type == type &&
      other.status == status &&
      other.genre == genre &&
      other.year == year &&
      other.q == q;

  @override
  int get hashCode => Object.hash(sort, type, status, genre, year, q);
}
