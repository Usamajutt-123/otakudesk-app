/// A locally-stored catalog reference (favorites / history / continue-watching).
library;

import 'dart:convert';

class LibraryItem {
  final String type; // 'anime' | 'manga'
  final String slug;
  final String title;
  final String? posterUrl;
  final String? subtitle; // e.g. "12 episodes", "Score 8.5"
  final int? lastEpisode; // for anime continue-watching
  final int? totalEpisodes;
  final DateTime? watchedAt;

  const LibraryItem({
    required this.type,
    required this.slug,
    required this.title,
    this.posterUrl,
    this.subtitle,
    this.lastEpisode,
    this.totalEpisodes,
    this.watchedAt,
  });

  bool get isAnime => type == 'anime';

  Map<String, dynamic> toJson() => {
        'type': type,
        'slug': slug,
        'title': title,
        'poster_url': posterUrl,
        'subtitle': subtitle,
        'last_episode': lastEpisode,
        'total_episodes': totalEpisodes,
        'watched_at': watchedAt?.toIso8601String(),
      };

  factory LibraryItem.fromJson(Map<String, dynamic> j) => LibraryItem(
        type: j['type'] == 'manga' ? 'manga' : 'anime',
        slug: j['slug'] ?? '',
        title: j['title'] ?? 'Untitled',
        posterUrl: j['poster_url'],
        subtitle: j['subtitle'],
        lastEpisode: j['last_episode'] is num ? (j['last_episode'] as num).toInt() : null,
        totalEpisodes: j['total_episodes'] is num ? (j['total_episodes'] as num).toInt() : null,
        watchedAt: j['watched_at'] != null ? DateTime.tryParse('${j['watched_at']}') : null,
      );

  String encode() => jsonEncode(toJson());

  static LibraryItem? decode(String raw) {
    try {
      final j = jsonDecode(raw);
      if (j is Map) return LibraryItem.fromJson(Map<String, dynamic>.from(j));
    } catch (_) {}
    return null;
  }
}
