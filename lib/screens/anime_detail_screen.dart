import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/catalog.dart';
import '../models/library_item.dart';
import '../providers/library_providers.dart';
import '../providers/providers.dart';
import '../widgets/common.dart';

class AnimeDetailScreen extends ConsumerStatefulWidget {
  const AnimeDetailScreen({super.key, required this.slug});

  final String? slug;

  @override
  ConsumerState<AnimeDetailScreen> createState() => _AnimeDetailScreenState();
}

class _AnimeDetailScreenState extends ConsumerState<AnimeDetailScreen> {
  bool _recorded = false;

  void _recordHistory(AnimeDetail d) {
    if (_recorded || widget.slug == null) return;
    _recorded = true;
    ref.read(historyProvider.notifier).add(LibraryItem(
          type: 'anime',
          slug: widget.slug!,
          title: d.anime.displayTitle,
          posterUrl: d.anime.posterUrl,
          subtitle: '${d.anime.episodesTotal ?? 0} episodes',
          totalEpisodes: d.anime.episodesTotal,
        ));
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slug == null) {
      return Scaffold(appBar: AppBar(), body: const EmptyView(message: 'Invalid anime.'));
    }
    final detail = ref.watch(animeDetailProvider(widget.slug!));

    return Scaffold(
      body: detail.when(
        loading: () => const Scaffold(body: LoadingView()),
        error: (e, _) => Scaffold(
          appBar: AppBar(),
          body: ErrorView(message: _friendly(e), onRetry: () => ref.invalidate(animeDetailProvider(widget.slug!))),
        ),
        data: (d) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _recordHistory(d));
          return _DetailView(detail: d);
        },
      ),
    );
  }

  String _friendly(Object e) => e.toString().replaceFirst('Exception: ', '');
}

class _DetailView extends ConsumerWidget {
  const _DetailView({required this.detail});

  final AnimeDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = detail.anime;
    final isFav = ref.watch(favoritesProvider).any((e) => e.type == 'anime' && e.slug == a.slug);

    final children = <Widget>[
      _Header(detail: detail, isFavorite: isFav),
      _InfoRow(anime: a),
      if (detail.description != null && detail.description!.isNotEmpty) _Synopsis(text: detail.description!),
      if (a.hindiDub || a.englishDub) _DubBadges(hindi: a.hindiDub, english: a.englishDub),
      if (detail.watchSources.isNotEmpty) _WatchSources(sources: detail.watchSources),
      if (detail.episodes.isNotEmpty) _Episodes(detail: detail),
      if (detail.characters.isNotEmpty) _Characters(characters: detail.characters),
      if (detail.staff.isNotEmpty) _Staff(staff: detail.staff),
      if (detail.relations.isNotEmpty) _Relations(relations: detail.relations),
      if (detail.recommendations.isNotEmpty) _Recommendations(recommendations: detail.recommendations),
      const SizedBox(height: 32),
    ];

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 240,
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                if (a.bannerUrl != null && a.bannerUrl!.isNotEmpty)
                  PosterImage(url: a.bannerUrl, fit: BoxFit.cover, borderRadius: 0)
                else
                  PosterImage(url: a.posterUrl, fit: BoxFit.cover, borderRadius: 0),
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
            padding: const EdgeInsets.only(top: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.detail, required this.isFavorite});

  final AnimeDetail detail;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) {
    final a = detail.anime;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(width: 120, height: 180, child: PosterImage(url: a.posterUrl, borderRadius: 14)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(a.displayTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, height: 1.2)),
                if (a.titleJapanese != null && a.titleJapanese!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(a.titleJapanese!, style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ScoreBadge(score: a.score),
                    StatusBadge(status: a.status),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _FavoriteButton(isFavorite: isFavorite, anime: a),
                    const SizedBox(width: 8),
                    if (a.trailerUrl != null && a.trailerUrl!.isNotEmpty)
                      OutlinedButton.icon(
                        onPressed: () => _open(context, a.trailerUrl!),
                        icon: const Icon(Icons.play_circle_outline, size: 18),
                        label: const Text('Trailer'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoriteButton extends ConsumerWidget {
  const _FavoriteButton({required this.isFavorite, required this.anime});

  final bool isFavorite;
  final Anime anime;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FilledButton.tonalIcon(
      onPressed: () {
        ref.read(favoritesProvider.notifier).toggle(LibraryItem(
              type: 'anime',
              slug: anime.slug ?? '',
              title: anime.displayTitle,
              posterUrl: anime.posterUrl,
              subtitle: '${anime.episodesTotal ?? 0} episodes',
              totalEpisodes: anime.episodesTotal,
            ));
      },
      icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, size: 18),
      label: Text(isFavorite ? 'Saved' : 'Favorite'),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.anime});

  final Anime anime;

  @override
  Widget build(BuildContext context) {
    final items = <(String, String)>[
      if (anime.type != null && anime.type!.isNotEmpty) ('Type', anime.type!),
      if (anime.status != null && anime.status!.isNotEmpty) ('Status', anime.status!),
      if (anime.episodesTotal != null) ('Episodes', '${anime.episodesTotal}'),
      if (anime.durationMin != null) ('Episode length', '${anime.durationMin} min'),
      if (anime.year != null) ('Year', '${anime.year}'),
      if (anime.season != null && anime.season!.isNotEmpty) ('Season', anime.season!),
      if (anime.rating != null && anime.rating!.isNotEmpty) ('Rating', anime.rating!),
      if (anime.popularity != null) ('Popularity', '#${anime.popularity}'),
      if (anime.rank != null) ('Rank', '#${anime.rank}'),
      if (anime.country != null && anime.country!.isNotEmpty) ('Country', anime.country!),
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

class _Synopsis extends StatelessWidget {
  const _Synopsis({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Synopsis', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(height: 1.5)),
        ],
      ),
    );
  }
}

class _DubBadges extends StatelessWidget {
  const _DubBadges({required this.hindi, required this.english});

  final bool hindi;
  final bool english;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Wrap(
        spacing: 8,
        children: [
          if (hindi) _badge(context, Icons.record_voice_over, 'Hindi Dub'),
          if (english) _badge(context, Icons.record_voice_over, 'English Dub'),
        ],
      ),
    );
  }

  Widget _badge(BuildContext context, IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary.withOpacity(0.14),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Theme.of(context).colorScheme.secondary),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.secondary)),
          ],
        ),
      );
}

class _WatchSources extends StatelessWidget {
  const _WatchSources({required this.sources});

  final List<WatchSource> sources;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Where to Watch', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: sources.map((s) {
              return OutlinedButton.icon(
                onPressed: () => _open(context, s.url!),
                icon: const Icon(Icons.open_in_new, size: 16),
                label: Text(s.provider ?? 'Watch'),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _Episodes extends ConsumerStatefulWidget {
  const _Episodes({required this.detail});

  final AnimeDetail detail;

  @override
  ConsumerState<_Episodes> createState() => _EpisodesState();
}

class _EpisodesState extends ConsumerState<_Episodes> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final eps = widget.detail.episodes;
    final visible = _showAll ? eps : eps.take(12).toList();
    final a = widget.detail.anime;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Episodes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          ...visible.map((e) => ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                leading: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('${e.number ?? '–'}', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                title: Text(e.title ?? 'Episode ${e.number ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: e.airedAt != null ? Text(e.airedAt!.split('T').first) : null,
                trailing: (e.sourceUrl != null && e.sourceUrl!.isNotEmpty)
                    ? IconButton(
                        icon: const Icon(Icons.open_in_new, size: 18),
                        onPressed: () => _open(context, e.sourceUrl!),
                      )
                    : null,
                onTap: () {
                  // mark progress for "continue watching"
                  ref.read(historyProvider.notifier).add(LibraryItem(
                        type: 'anime',
                        slug: a.slug ?? '',
                        title: a.displayTitle,
                        posterUrl: a.posterUrl,
                        subtitle: 'Episode ${e.number} of ${a.episodesTotal ?? '?'}',
                        lastEpisode: e.number,
                        totalEpisodes: a.episodesTotal,
                      ));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Marked as watched up to episode ${e.number}')),
                  );
                },
              )),
          if (!_showAll && eps.length > 12)
            Center(
              child: TextButton(
                onPressed: () => setState(() => _showAll = true),
                child: Text('Show all ${eps.length} episodes'),
              ),
            ),
        ],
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
            height: 170,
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
                      SizedBox(width: 104, height: 130, child: PosterImage(url: c.imageUrl, borderRadius: 10)),
                      const SizedBox(height: 6),
                      Text(c.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      if (c.role != null)
                        Text(c.role!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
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

class _Staff extends StatelessWidget {
  const _Staff({required this.staff});

  final List<Staff> staff;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Staff', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          ...staff.take(15).map((s) => ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.person_outline, size: 20),
                title: Text(s.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: s.role != null ? Text(s.role!) : null,
              )),
        ],
      ),
    );
  }
}

class _Relations extends StatelessWidget {
  const _Relations({required this.relations});

  final List<Relation> relations;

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
          SizedBox(
            height: 170,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: relations.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final r = relations[i];
                return SizedBox(
                  width: 104,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 104,
                        height: 130,
                        child: GestureDetector(
                          onTap: r.anime.slug != null
                              ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AnimeDetailScreen(slug: r.anime.slug)))
                              : null,
                          child: PosterImage(url: r.anime.posterUrl, borderRadius: 10),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(r.relation ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
                      Text(r.anime.displayTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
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

class _Recommendations extends StatelessWidget {
  const _Recommendations({required this.recommendations});

  final List<Recommendation> recommendations;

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
                              ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AnimeDetailScreen(slug: r.slug)))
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
                      Text(r.titleEnglish ?? r.title ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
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

Future<void> _open(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open link')));
    }
  }
}
