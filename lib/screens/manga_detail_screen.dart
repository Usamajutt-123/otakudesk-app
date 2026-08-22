import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/catalog.dart';
import '../models/library_item.dart';
import '../providers/library_providers.dart';
import '../providers/providers.dart';
import '../widgets/common.dart';

class MangaDetailScreen extends ConsumerStatefulWidget {
  const MangaDetailScreen({super.key, required this.slug});

  final String? slug;

  @override
  ConsumerState<MangaDetailScreen> createState() => _MangaDetailScreenState();
}

class _MangaDetailScreenState extends ConsumerState<MangaDetailScreen> {
  bool _recorded = false;

  void _recordHistory(MangaDetail d) {
    if (_recorded || widget.slug == null) return;
    _recorded = true;
    ref.read(historyProvider.notifier).add(LibraryItem(
          type: 'manga',
          slug: widget.slug!,
          title: d.manga.displayTitle,
          posterUrl: d.manga.posterUrl,
          subtitle: '${d.manga.chapters ?? 0} chapters',
        ));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slug == null) {
      return Scaffold(appBar: AppBar(), body: const EmptyView(message: 'Invalid manga.'));
    }
    final detail = ref.watch(mangaDetailProvider(widget.slug!));

    return detail.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(message: e.toString().replaceFirst('Exception: ', ''), onRetry: () => ref.invalidate(mangaDetailProvider(widget.slug!))),
      ),
      data: (d) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _recordHistory(d));
        return _MangaView(detail: d);
      },
    );
  }
}

class _MangaView extends ConsumerWidget {
  const _MangaView({required this.detail});

  final MangaDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = detail.manga;
    final isFav = ref.watch(favoritesProvider).any((e) => e.type == 'manga' && e.slug == m.slug);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 240,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                if (m.bannerUrl != null && m.bannerUrl!.isNotEmpty)
                  PosterImage(url: m.bannerUrl, fit: BoxFit.cover, borderRadius: 0)
                else
                  PosterImage(url: m.posterUrl, fit: BoxFit.cover, borderRadius: 0),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black87],
                      stops: [0.3, 1.0],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      SizedBox(width: 120, height: 180, child: PosterImage(url: m.posterUrl, borderRadius: 14)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m.displayTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.2)),
                            const SizedBox(height: 10),
                            Wrap(spacing: 6, runSpacing: 6, children: [ScoreBadge(score: m.score), StatusBadge(status: m.status)]),
                            const SizedBox(height: 12),
                            FilledButton.tonalIcon(
                              onPressed: () {
                                ref.read(favoritesProvider.notifier).toggle(LibraryItem(
                                      type: 'manga',
                                      slug: m.slug ?? '',
                                      title: m.displayTitle,
                                      posterUrl: m.posterUrl,
                                      subtitle: '${m.chapters ?? 0} chapters',
                                    ));
                              },
                              icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, size: 18),
                              label: Text(isFav ? 'Saved' : 'Favorite'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                _InfoRow(manga: m),
                if (detail.description != null && detail.description!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Synopsis', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Text(detail.description!, style: const TextStyle(height: 1.5)),
                      ],
                    ),
                  ),
                if (m.authors.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Authors', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: m.authors.map((a) {
                            final name = a is Map ? (a['name'] ?? a['role'] ?? '') : '$a';
                            return Chip(label: Text('$name'));
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                if (detail.characters.isNotEmpty) _Characters(characters: detail.characters),
                if (detail.relations.isNotEmpty) _Relations(relations: detail.relations),
                if (detail.recommendations.isNotEmpty) _Recommendations(recommendations: detail.recommendations),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.manga});

  final Manga manga;

  @override
  Widget build(BuildContext context) {
    final items = <(String, String)>[
      if (manga.type != null && manga.type!.isNotEmpty) ('Type', manga.type!),
      if (manga.status != null && manga.status!.isNotEmpty) ('Status', manga.status!),
      if (manga.chapters != null) ('Chapters', '${manga.chapters}'),
      if (manga.volumes != null) ('Volumes', '${manga.volumes}'),
      if (manga.year != null) ('Year', '${manga.year}'),
      if (manga.popularity != null) ('Popularity', '#${manga.popularity}'),
      if (manga.serialization.isNotEmpty) ('Serialization', manga.serialization.map((s) => '$s').join(', ')),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: items
            .map((e) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.$1, style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                      const SizedBox(height: 2),
                      Text(e.$2, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _Characters extends StatelessWidget {
  const _Characters({required this.characters});

  final List<Character> characters;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Characters', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: characters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final c = characters[i];
                return SizedBox(
                  width: 104,
                  child: Column(
                    children: [
                      SizedBox(width: 104, height: 110, child: PosterImage(url: c.imageUrl, borderRadius: 10)),
                      const SizedBox(height: 6),
                      Text(c.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Relations extends StatelessWidget {
  const _Relations({required this.relations});

  final List<MangaRelation> relations;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Relations', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 10),
          ...relations.map((r) => ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                leading: r.posterUrl != null
                    ? SizedBox(width: 40, height: 56, child: PosterImage(url: r.posterUrl, borderRadius: 8))
                    : const SizedBox(width: 40, height: 56, child: Icon(Icons.auto_stories_outlined)),
                title: Text(r.displayTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(r.relation ?? ''),
                onTap: r.slug != null
                    ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MangaDetailScreen(slug: r.slug)))
                    : null,
              )),
        ],
      ),
    );
  }
}

class _Recommendations extends StatelessWidget {
  const _Recommendations({required this.recommendations});

  final List<MangaRecommendation> recommendations;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Recommendations', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 170,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: recommendations.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final r = recommendations[i];
                return SizedBox(
                  width: 104,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 104,
                        height: 130,
                        child: GestureDetector(
                          onTap: r.slug != null
                              ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MangaDetailScreen(slug: r.slug)))
                              : null,
                          child: Stack(
                            children: [
                              PosterImage(url: r.posterUrl, borderRadius: 10),
                              if (r.score != null) Positioned(top: 6, left: 6, child: ScoreBadge(score: r.score)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(r.displayTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
