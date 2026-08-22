import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/catalog.dart';
import '../providers/providers.dart';
import '../widgets/catalog_cards.dart';
import '../widgets/common.dart';
import 'anime_detail_screen.dart';
import 'manga_detail_screen.dart';

/// Instant search across anime + manga.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _query = value.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final results = _query.isEmpty ? null : ref.watch(searchProvider(_query));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _controller,
              onChanged: _onChanged,
              autofocus: false,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search anime or manga…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                filled: true,
              ),
            ),
          ),
          Expanded(child: _buildResults(results)),
        ],
      ),
    );
  }

  Widget _buildResults(AsyncValue<({List<Anime> anime, List<Manga> manga})>? results) {
    if (_query.isEmpty) {
      return const EmptyView(message: 'Type to search the catalog.', icon: Icons.search);
    }
    if (results == null) return const LoadingView();

    return results.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(message: _friendly(e), onRetry: () => ref.invalidate(searchProvider(_query))),
      data: (d) {
        final anime = d.anime;
        final manga = d.manga;
        if (anime.isEmpty && manga.isEmpty) {
          return EmptyView(message: 'No results for "$_query".', icon: Icons.search_off);
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            if (anime.isNotEmpty) _header('Anime'),
            if (anime.isNotEmpty)
              ...anime.map((a) => _resultTile(
                    leading: a.posterUrl,
                    title: a.displayTitle,
                    subtitle: _animeSubtitle(a),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AnimeDetailScreen(slug: a.slug))),
                  )),
            if (manga.isNotEmpty) _header('Manga'),
            if (manga.isNotEmpty)
              ...manga.map((m) => _resultTile(
                    leading: m.posterUrl,
                    title: m.displayTitle,
                    subtitle: _mangaSubtitle(m),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MangaDetailScreen(slug: m.slug))),
                  )),
          ],
        );
      },
    );
  }

  Widget _header(String label) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 6),
        child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      );

  Widget _resultTile({
    required String? leading,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: SizedBox(width: 40, height: 56, child: PosterImage(url: leading, borderRadius: 8)),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: onTap,
    );
  }

  String _animeSubtitle(Anime a) {
    final parts = <String>[];
    if (a.type != null && a.type!.isNotEmpty) parts.add(a.type!);
    if (a.score != null) parts.add('★ ${a.score}');
    if (a.year != null) parts.add('${a.year}');
    return parts.join(' · ');
  }

  String _mangaSubtitle(Manga m) {
    final parts = <String>[];
    if (m.type != null && m.type!.isNotEmpty) parts.add(m.type!);
    if (m.score != null) parts.add('★ ${m.score}');
    if (m.year != null) parts.add('${m.year}');
    return parts.join(' · ');
  }

  String _friendly(Object e) => e.toString().replaceFirst('Exception: ', '');
}
