import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/catalog.dart';
import '../providers/paged_controller.dart';
import '../providers/providers.dart';
import '../widgets/catalog_cards.dart';
import '../widgets/paged_grid.dart';
import 'anime_detail_screen.dart';

/// A generic, paginated anime list (used by genres, studios and "see all").
class AnimeListScreen extends ConsumerStatefulWidget {
  const AnimeListScreen({super.key, required this.title, required this.query});

  final String title;
  final AnimeQuery query;

  @override
  ConsumerState<AnimeListScreen> createState() => _AnimeListScreenState();
}

class _AnimeListScreenState extends ConsumerState<AnimeListScreen> {
  late final PagedListController<Anime> _controller;

  @override
  void initState() {
    super.initState();
    final q = widget.query;
    _controller = PagedListController<Anime>((page) => ref.read(apiRepositoryProvider).fetchAnime(
          page: page,
          limit: 24,
          sort: q.sort,
          type: q.type,
          status: q.status,
          genre: q.genre,
          studio: q.studio,
          year: q.year,
          season: q.season,
          q: q.q,
          dub: q.dub,
        ));
    _controller.refresh();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w800))),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => PagedGrid<Anime>(
          items: _controller.items,
          loading: _controller.loading,
          loadingMore: _controller.loadingMore,
          hasMore: _controller.hasMore,
          error: _controller.error,
          onRefresh: _controller.refresh,
          onLoadMore: _controller.loadNext,
          emptyMessage: 'No anime found.',
          itemBuilder: (context, a, i) => AnimeCard(
            anime: a,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AnimeDetailScreen(slug: a.slug))),
          ),
        ),
      ),
    );
  }
}
