import 'package:flutter/material.dart';

import '../models/catalog.dart';
import 'common.dart';

/// A poster card for an anime. The poster region flexes to fill available
/// vertical space, so the card is overflow-safe in both horizontal rows and
/// grids (constrain the width via a SizedBox / grid cell).
class AnimeCard extends StatelessWidget {
  const AnimeCard({super.key, required this.anime, this.onTap});

  final Anime anime;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: PosterImage(url: anime.posterUrl, fit: BoxFit.cover),
                ),
                Positioned(top: 6, left: 6, child: ScoreBadge(score: anime.score)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            anime.displayTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, height: 1.2),
          ),
          const SizedBox(height: 2),
          Text(
            _subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  String get _subtitle {
    final parts = <String>[];
    if (anime.type != null && anime.type!.isNotEmpty) parts.add(anime.type!);
    if (anime.episodesTotal != null) parts.add('${anime.episodesTotal} eps');
    if (anime.year != null) parts.add('${anime.year}');
    return parts.join(' · ');
  }
}

/// A cover card for a manga.
class MangaCard extends StatelessWidget {
  const MangaCard({super.key, required this.manga, this.onTap});

  final Manga manga;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: PosterImage(url: manga.posterUrl, fit: BoxFit.cover),
                ),
                Positioned(top: 6, left: 6, child: ScoreBadge(score: manga.score)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            manga.displayTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, height: 1.2),
          ),
          const SizedBox(height: 2),
          Text(
            _subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  String get _subtitle {
    final parts = <String>[];
    if (manga.type != null && manga.type!.isNotEmpty) parts.add(manga.type!);
    if (manga.chapters != null) parts.add('${manga.chapters} ch');
    if (manga.year != null) parts.add('${manga.year}');
    return parts.join(' · ');
  }
}

/// Renders a single item from a homepage section at a fixed [width].
class SectionItemCard extends StatelessWidget {
  const SectionItemCard({super.key, required this.item, this.onTap, this.width = 140});

  final dynamic item;
  final VoidCallback? onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: item is Anime
          ? AnimeCard(anime: item as Anime, onTap: onTap)
          : item is Manga
              ? MangaCard(manga: item as Manga, onTap: onTap)
              : const SizedBox.shrink(),
    );
  }
}
