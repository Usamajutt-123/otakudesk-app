import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/catalog.dart';
import '../providers/paged_controller.dart';
import '../providers/providers.dart';
import '../widgets/catalog_cards.dart';
import '../widgets/paged_grid.dart';
import 'anime_detail_screen.dart';
import 'genres_screen.dart';
import 'manga_detail_screen.dart';
import 'studios_screen.dart';

/// Browse: anime/manga catalogs with quick filters, plus shortcuts to
/// Genres and Studios.
class BrowseScreen extends StatelessWidget {
  const BrowseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Browse', style: TextStyle(fontWeight: FontWeight.w800)),
          bottom: const TabBar(tabs: [Tab(text: 'Anime'), Tab(text: 'Manga')]),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const GenresScreen())),
                      icon: const Icon(Icons.category_outlined, size: 18),
                      label: const Text('Genres'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StudiosScreen())),
                      icon: const Icon(Icons.business_outlined, size: 18),
                      label: const Text('Studios'),
                    ),
                  ),
                ],
              ),
            ),
            const Expanded(
              child: TabBarView(children: [_AnimeBrowseTab(), _MangaBrowseTab()]),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimeBrowseTab extends ConsumerStatefulWidget {
  const _AnimeBrowseTab();

  @override
  ConsumerState<_AnimeBrowseTab> createState() => _AnimeBrowseTabState();
}

class _AnimeBrowseTabState extends ConsumerState<_AnimeBrowseTab> {
  static const _filters = <(String, AnimeQuery)>[
    ('Trending', AnimeQuery(sort: 'popularity')),
    ('Top Rated', AnimeQuery(sort: 'rating')),
    ('Newest', AnimeQuery(sort: 'newest')),
    ('Ongoing', AnimeQuery(status: 'ongoing')),
    ('Upcoming', AnimeQuery(status: 'upcoming')),
    ('Completed', AnimeQuery(status: 'completed')),
    ('Movies', AnimeQuery(type: 'Movie')),
    ('Hindi Dub', AnimeQuery(dub: 'hindi')),
    ('English Dub', AnimeQuery(dub: 'english')),
  ];

  late PagedListController<Anime> _controller;
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    _controller = _make(_filters[0].$2);
    _controller.refresh();
  }

  PagedListController<Anime> _make(AnimeQuery q) {
    return PagedListController<Anime>((page) => ref.read(apiRepositoryProvider).fetchAnime(
          page: page,
          limit: 24,
          sort: q.sort,
          type: q.type,
          status: q.status,
          dub: q.dub,
        ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int i) {
    setState(() {
      _selected = i;
      _controller.dispose();
      _controller = _make(_filters[i].$2);
      _controller.refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            itemCount: _filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final selected = i == _selected;
              return ChoiceChip(
                label: Text(_filters[i].$1),
                selected: selected,
                onSelected: (_) => _select(i),
              );
            },
          ),
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => PagedGrid<Anime>(
              items: _controller.items,
              loading: _controller.loading,
              loadingMore: _controller.loadingMore,
              hasMore: _controller.hasMore,
              error: _controller.error,
              onRefresh: _controller.refresh,
              onLoadMore: _controller.loadNext,
              emptyMessage: 'No anime found for this filter.',
              itemBuilder: (context, a, i) => AnimeCard(
                anime: a,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AnimeDetailScreen(slug: a.slug))),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MangaBrowseTab extends ConsumerStatefulWidget {
  const _MangaBrowseTab();

  @override
  ConsumerState<_MangaBrowseTab> createState() => _MangaBrowseTabState();
}

class _MangaBrowseTabState extends ConsumerState<_MangaBrowseTab> {
  static const _filters = <(String, MangaQuery)>[
    ('Popular', MangaQuery(sort: 'popularity')),
    ('Top Rated', MangaQuery(sort: 'rating')),
    ('Newest', MangaQuery(sort: 'newest')),
    ('Ongoing', MangaQuery(status: 'ongoing')),
    ('Upcoming', MangaQuery(status: 'upcoming')),
    ('Completed', MangaQuery(status: 'completed')),
    ('Most Chapters', MangaQuery(sort: 'chapters')),
  ];

  late PagedListController<Manga> _controller;
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    _controller = _make(_filters[0].$2);
    _controller.refresh();
  }

  PagedListController<Manga> _make(MangaQuery q) {
    return PagedListController<Manga>((page) => ref.read(apiRepositoryProvider).fetchManga(
          page: page,
          limit: 24,
          sort: q.sort,
          type: q.type,
          status: q.status,
        ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int i) {
    setState(() {
      _selected = i;
      _controller.dispose();
      _controller = _make(_filters[i].$2);
      _controller.refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            itemCount: _filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final selected = i == _selected;
              return ChoiceChip(
                label: Text(_filters[i].$1),
                selected: selected,
                onSelected: (_) => _select(i),
              );
            },
          ),
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => PagedGrid<Manga>(
              items: _controller.items,
              loading: _controller.loading,
              loadingMore: _controller.loadingMore,
              hasMore: _controller.hasMore,
              error: _controller.error,
              onRefresh: _controller.refresh,
              onLoadMore: _controller.loadNext,
              emptyMessage: 'No manga found for this filter.',
              itemBuilder: (context, m, i) => MangaCard(
                manga: m,
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MangaDetailScreen(slug: m.slug))),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
