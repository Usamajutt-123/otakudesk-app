/// Data models for the OTAKUDESK catalog, mirrored from the public API
/// (GET /api/v1/*). All parsing is defensive so a missing/renamed field can
/// never crash the UI.
library;

double? _d(dynamic v) => v == null ? null : (v is num ? v.toDouble() : double.tryParse('$v'));
int? _i(dynamic v) => v == null ? null : (v is num ? v.toInt() : int.tryParse('$v'));
String? _s(dynamic v) => v == null ? null : '$v';
List<T> _list<T>(dynamic v) => v is List ? v.cast<T>() : <T>[];

/// A lightweight genre/studio tag.
class Genre {
  final String? name;
  final String? slug;

  const Genre({this.name, this.slug});

  factory Genre.fromJson(dynamic j) {
    if (j is String) return Genre(name: j);
    if (j is Map) {
      return Genre(
        name: j['name'] is String ? j['name'] : null,
        slug: j['slug'] is String ? j['slug'] : null,
      );
    }
    return const Genre();
  }
}

class Studio {
  final String? name;
  final String? slug;

  const Studio({this.name, this.slug});

  factory Studio.fromJson(dynamic j) {
    if (j is String) return Studio(name: j);
    if (j is Map) {
      return Studio(
        name: j['name'] is String ? j['name'] : null,
        slug: j['slug'] is String ? j['slug'] : null,
      );
    }
    return const Studio();
  }
}

/// An anime entry as returned in lists / homepage sections.
class Anime {
  final int? id;
  final String? slug;
  final String? title;
  final String? titleEnglish;
  final String? titleJapanese;
  final String? posterUrl;
  final String? bannerUrl;
  final String? coverUrl;
  final String? type;
  final String? status;
  final int? episodesTotal;
  final int? durationMin;
  final double? score;
  final int? scoredBy;
  final int? rank;
  final int? popularity;
  final int? members;
  final int? favoritesCount;
  final int? year;
  final String? season;
  final String? airedFrom;
  final String? airedTo;
  final String? rating;
  final String? country;
  final List<Genre> genres;
  final List<Studio> studios;
  final String? trailerUrl;
  final bool hindiDub;
  final bool englishDub;
  final String episodeUnit;

  const Anime({
    this.id,
    this.slug,
    this.title,
    this.titleEnglish,
    this.titleJapanese,
    this.posterUrl,
    this.bannerUrl,
    this.coverUrl,
    this.type,
    this.status,
    this.episodesTotal,
    this.durationMin,
    this.score,
    this.scoredBy,
    this.rank,
    this.popularity,
    this.members,
    this.favoritesCount,
    this.year,
    this.season,
    this.airedFrom,
    this.airedTo,
    this.rating,
    this.country,
    this.genres = const [],
    this.studios = const [],
    this.trailerUrl,
    this.hindiDub = false,
    this.englishDub = false,
    this.episodeUnit = 'episodes',
  });

  String get displayTitle => titleEnglish?.isNotEmpty == true ? titleEnglish! : (title ?? 'Untitled');

  factory Anime.fromJson(Map<String, dynamic> j) => Anime(
        id: _i(j['id']),
        slug: _s(j['slug']),
        title: _s(j['title']),
        titleEnglish: _s(j['title_english']),
        titleJapanese: _s(j['title_japanese']),
        posterUrl: _s(j['poster_url']),
        bannerUrl: _s(j['banner_url']),
        coverUrl: _s(j['cover_url']),
        type: _s(j['type']),
        status: _s(j['status']),
        episodesTotal: _i(j['episodes_total']),
        durationMin: _i(j['duration_min']),
        score: _d(j['score']),
        scoredBy: _i(j['scored_by']),
        rank: _i(j['rank']),
        popularity: _i(j['popularity']),
        members: _i(j['members']),
        favoritesCount: _i(j['favorites_count']),
        year: _i(j['year']),
        season: _s(j['season']),
        airedFrom: _s(j['aired_from']),
        airedTo: _s(j['aired_to']),
        rating: _s(j['rating']),
        country: _s(j['country']),
        genres: _list<dynamic>(j['genres']).map((g) => Genre.fromJson(g)).toList(),
        studios: _list<dynamic>(j['studios']).map((s) => Studio.fromJson(s)).toList(),
        trailerUrl: _s(j['trailer_url']),
        hindiDub: j['hindi_dub'] == true,
        englishDub: j['english_dub'] == true,
        episodeUnit: _s(j['episode_unit']) ?? 'episodes',
      );
}

class Episode {
  final int? number;
  final String? title;
  final String? titleJapanese;
  final String? airedAt;
  final int? durationMin;
  final String? synopsis;
  final bool filler;
  final bool recap;
  final String? sourceUrl;

  const Episode({
    this.number,
    this.title,
    this.titleJapanese,
    this.airedAt,
    this.durationMin,
    this.synopsis,
    this.filler = false,
    this.recap = false,
    this.sourceUrl,
  });

  factory Episode.fromJson(Map<String, dynamic> j) => Episode(
        number: _i(j['number']),
        title: _s(j['title']),
        titleJapanese: _s(j['title_japanese']),
        airedAt: _s(j['aired_at']),
        durationMin: _i(j['duration_min']),
        synopsis: _s(j['synopsis']),
        filler: j['filler'] == true,
        recap: j['recap'] == true,
        sourceUrl: _s(j['source_url']),
      );
}

class Character {
  final String? name;
  final String? nameJapanese;
  final String? role;
  final String? imageUrl;
  final String? voiceActorName;
  final String? voiceActorLang;

  const Character({
    this.name,
    this.nameJapanese,
    this.role,
    this.imageUrl,
    this.voiceActorName,
    this.voiceActorLang,
  });

  factory Character.fromJson(Map<String, dynamic> j) => Character(
        name: _s(j['name']),
        nameJapanese: _s(j['name_japanese']),
        role: _s(j['role']),
        imageUrl: _s(j['image_url']),
        voiceActorName: _s(j['voice_actor_name']),
        voiceActorLang: _s(j['voice_actor_lang']),
      );
}

class Staff {
  final String? name;
  final String? role;
  final String? imageUrl;

  const Staff({this.name, this.role, this.imageUrl});

  factory Staff.fromJson(Map<String, dynamic> j) => Staff(
        name: _s(j['name']),
        role: _s(j['role']),
        imageUrl: _s(j['image_url']),
      );
}

/// A related anime (sequel/prequel/adaptation/...).
class Relation {
  final String? relation;
  final Anime anime;

  const Relation({this.relation, required this.anime});

  factory Relation.fromJson(Map<String, dynamic> j) {
    final a = j['anime'];
    return Relation(
      relation: _s(j['relation']),
      anime: a is Map<String, dynamic> ? Anime.fromJson(a) : const Anime(),
    );
  }
}

/// A recommendation (similar anime).
class Recommendation {
  final String? slug;
  final String? title;
  final String? titleEnglish;
  final String? posterUrl;
  final double? score;
  final int? year;
  final int? votes;

  const Recommendation({
    this.slug,
    this.title,
    this.titleEnglish,
    this.posterUrl,
    this.score,
    this.year,
    this.votes,
  });

  factory Recommendation.fromJson(Map<String, dynamic> j) => Recommendation(
        slug: _s(j['slug']),
        title: _s(j['title']),
        titleEnglish: _s(j['title_english']),
        posterUrl: _s(j['poster_url']),
        score: _d(j['score']),
        year: _i(j['year']),
        votes: _i(j['votes']),
      );
}

class WatchSource {
  final String? provider;
  final String? url;
  final String? kind;

  const WatchSource({this.provider, this.url, this.kind});

  factory WatchSource.fromJson(Map<String, dynamic> j) => WatchSource(
        provider: _s(j['provider']),
        url: _s(j['url']),
        kind: _s(j['kind']),
      );
}

/// Full anime detail (extends the card fields with relational data).
class AnimeDetail {
  final Anime anime;
  final String? description;
  final List<String> altTitles;
  final String? trailerEmbed;
  final List<Studio> producers;
  final String? source;
  final List<dynamic> externalLinks;
  final int? viewCount;
  final List<Episode> episodes;
  final List<Character> characters;
  final List<Staff> staff;
  final List<Relation> relations;
  final List<Recommendation> recommendations;
  final List<WatchSource> watchSources;

  const AnimeDetail({
    required this.anime,
    this.description,
    this.altTitles = const [],
    this.trailerEmbed,
    this.producers = const [],
    this.source,
    this.externalLinks = const [],
    this.viewCount,
    this.episodes = const [],
    this.characters = const [],
    this.staff = const [],
    this.relations = const [],
    this.recommendations = const [],
    this.watchSources = const [],
  });

  factory AnimeDetail.fromJson(Map<String, dynamic> j) => AnimeDetail(
        anime: Anime.fromJson(j),
        description: _s(j['description']),
        altTitles: _list<String>(j['alt_titles']),
        trailerEmbed: _s(j['trailer_embed']),
        producers: _list<dynamic>(j['producers']).map((p) => Studio.fromJson(p)).toList(),
        source: _s(j['source']),
        externalLinks: _list<dynamic>(j['external_links']),
        viewCount: _i(j['view_count']),
        episodes: _list<dynamic>(j['episodes']).whereType<Map>().map((e) => Episode.fromJson(Map<String, dynamic>.from(e))).toList(),
        characters: _list<dynamic>(j['characters']).whereType<Map>().map((c) => Character.fromJson(Map<String, dynamic>.from(c))).toList(),
        staff: _list<dynamic>(j['staff']).whereType<Map>().map((s) => Staff.fromJson(Map<String, dynamic>.from(s))).toList(),
        relations: _list<dynamic>(j['relations']).whereType<Map>().map((r) => Relation.fromJson(Map<String, dynamic>.from(r))).toList(),
        recommendations: _list<dynamic>(j['recommendations']).whereType<Map>().map((r) => Recommendation.fromJson(Map<String, dynamic>.from(r))).toList(),
        watchSources: _list<dynamic>(j['watch_sources']).whereType<Map>().map((w) => WatchSource.fromJson(Map<String, dynamic>.from(w))).toList(),
      );
}

/// A manga entry.
class Manga {
  final int? id;
  final String? slug;
  final String? title;
  final String? titleEnglish;
  final String? titleJapanese;
  final String? posterUrl;
  final String? bannerUrl;
  final String? type;
  final String? status;
  final int? chapters;
  final int? volumes;
  final double? score;
  final int? scoredBy;
  final int? popularity;
  final int? favoritesCount;
  final int? year;
  final List<Genre> genres;
  final List<dynamic> authors;
  final List<dynamic> serialization;
  final String? country;

  const Manga({
    this.id,
    this.slug,
    this.title,
    this.titleEnglish,
    this.titleJapanese,
    this.posterUrl,
    this.bannerUrl,
    this.type,
    this.status,
    this.chapters,
    this.volumes,
    this.score,
    this.scoredBy,
    this.popularity,
    this.favoritesCount,
    this.year,
    this.genres = const [],
    this.authors = const [],
    this.serialization = const [],
    this.country,
  });

  String get displayTitle => titleEnglish?.isNotEmpty == true ? titleEnglish! : (title ?? 'Untitled');

  factory Manga.fromJson(Map<String, dynamic> j) => Manga(
        id: _i(j['id']),
        slug: _s(j['slug']),
        title: _s(j['title']),
        titleEnglish: _s(j['title_english']),
        titleJapanese: _s(j['title_japanese']),
        posterUrl: _s(j['poster_url']),
        bannerUrl: _s(j['banner_url']),
        type: _s(j['type']),
        status: _s(j['status']),
        chapters: _i(j['chapters']),
        volumes: _i(j['volumes']),
        score: _d(j['score']),
        scoredBy: _i(j['scored_by']),
        popularity: _i(j['popularity']),
        favoritesCount: _i(j['favorites_count']),
        year: _i(j['year']),
        genres: _list<dynamic>(j['genres']).map((g) => Genre.fromJson(g)).toList(),
        authors: _list<dynamic>(j['authors']),
        serialization: _list<dynamic>(j['serialization']),
        country: _s(j['country']),
      );
}

/// A related manga (resolved from the backend; slug may be null for entries
/// not in the catalog, in which case only the title + relation are shown).
class MangaRelation {
  final String? relation;
  final String? slug;
  final String? title;
  final String? titleEnglish;
  final String? posterUrl;
  final String? type;
  final String? status;
  final double? score;
  final int? year;

  const MangaRelation({
    this.relation,
    this.slug,
    this.title,
    this.titleEnglish,
    this.posterUrl,
    this.type,
    this.status,
    this.score,
    this.year,
  });

  String get displayTitle => titleEnglish?.isNotEmpty == true ? titleEnglish! : (title ?? 'Unknown');

  factory MangaRelation.fromJson(Map<String, dynamic> j) => MangaRelation(
        relation: _s(j['relation']),
        slug: _s(j['slug']),
        title: _s(j['title']),
        titleEnglish: _s(j['title_english']),
        posterUrl: _s(j['poster_url']),
        type: _s(j['type']),
        status: _s(j['status']),
        score: _d(j['score']),
        year: _i(j['year']),
      );
}

class MangaRecommendation {
  final String? slug;
  final String? title;
  final String? titleEnglish;
  final String? posterUrl;
  final double? score;
  final int? year;

  const MangaRecommendation({
    this.slug,
    this.title,
    this.titleEnglish,
    this.posterUrl,
    this.score,
    this.year,
  });

  String get displayTitle => titleEnglish?.isNotEmpty == true ? titleEnglish! : (title ?? 'Unknown');

  factory MangaRecommendation.fromJson(Map<String, dynamic> j) => MangaRecommendation(
        slug: _s(j['slug']),
        title: _s(j['title']),
        titleEnglish: _s(j['title_english']),
        posterUrl: _s(j['poster_url']),
        score: _d(j['score']),
        year: _i(j['year']),
      );
}

class MangaDetail {
  final Manga manga;
  final String? description;
  final List<String> altTitles;
  final List<Character> characters;
  final List<MangaRelation> relations;
  final List<MangaRecommendation> recommendations;
  final List<dynamic> externalLinks;
  final int? viewCount;

  const MangaDetail({
    required this.manga,
    this.description,
    this.altTitles = const [],
    this.characters = const [],
    this.relations = const [],
    this.recommendations = const [],
    this.externalLinks = const [],
    this.viewCount,
  });

  factory MangaDetail.fromJson(Map<String, dynamic> j) => MangaDetail(
        manga: Manga.fromJson(j),
        description: _s(j['description']),
        altTitles: _list<String>(j['alt_titles']),
        characters: _list<dynamic>(j['characters']).whereType<Map>().map((c) => Character.fromJson(Map<String, dynamic>.from(c))).toList(),
        relations: _list<dynamic>(j['relations']).whereType<Map>().map((r) => MangaRelation.fromJson(Map<String, dynamic>.from(r))).toList(),
        recommendations: _list<dynamic>(j['recommendations']).whereType<Map>().map((r) => MangaRecommendation.fromJson(Map<String, dynamic>.from(r))).toList(),
        externalLinks: _list<dynamic>(j['external_links']),
        viewCount: _i(j['view_count']),
      );
}

/// A homepage section (admin-controlled) with its items.
class HomeSection {
  final String? key;
  final String? title;
  final String? subtitle;
  final String? sectionType;
  final String? source;
  final String? sourceValue;
  final int? itemCount;
  final List<dynamic> items; // Anime or Manga depending on section_type

  const HomeSection({
    this.key,
    this.title,
    this.subtitle,
    this.sectionType,
    this.source,
    this.sourceValue,
    this.itemCount,
    this.items = const [],
  });

  bool get isManga => (sectionType ?? 'anime-list') == 'manga-list';

  factory HomeSection.fromJson(Map<String, dynamic> j) {
    final isManga = (_s(j['section_type']) ?? 'anime-list') == 'manga-list';
    final rawItems = _list<dynamic>(j['items']);
    final items = isManga
        ? rawItems.whereType<Map>().map((e) => Manga.fromJson(Map<String, dynamic>.from(e))).toList()
        : rawItems.whereType<Map>().map((e) => Anime.fromJson(Map<String, dynamic>.from(e))).toList();
    return HomeSection(
      key: _s(j['key']),
      title: _s(j['title']),
      subtitle: _s(j['subtitle']),
      sectionType: _s(j['section_type']),
      source: _s(j['source']),
      sourceValue: _s(j['source_value']),
      itemCount: _i(j['item_count']),
      items: items,
    );
  }
}

/// Full homepage payload.
class Home {
  final List<Anime> heroSlides;
  final List<HomeSection> sections;

  const Home({this.heroSlides = const [], this.sections = const []});

  factory Home.fromJson(Map<String, dynamic> j) => Home(
        heroSlides: _list<dynamic>(j['hero_slides'])
            .whereType<Map>()
            .map((h) => Anime.fromJson(Map<String, dynamic>.from(h)))
            .toList(),
        sections: _list<dynamic>(j['sections'])
            .whereType<Map>()
            .map((s) => HomeSection.fromJson(Map<String, dynamic>.from(s)))
            .toList(),
      );
}

/// A genre/studio catalog row (for the browse taxonomy screens).
class TaxonomyEntry {
  final int? id;
  final String? name;
  final String? slug;
  final String? description;
  final int? animeCount;

  const TaxonomyEntry({this.id, this.name, this.slug, this.description, this.animeCount});

  factory TaxonomyEntry.fromJson(Map<String, dynamic> j) => TaxonomyEntry(
        id: _i(j['id']),
        name: _s(j['name']),
        slug: _s(j['slug']),
        description: _s(j['description']),
        animeCount: _i(j['anime_count']),
      );
}

/// A paginated list response envelope.
class PagedResult<T> {
  final List<T> items;
  final int total;
  final int page;
  final int limit;
  final int pages;

  const PagedResult({required this.items, required this.total, required this.page, required this.limit, required this.pages});

  bool get hasMore => page < pages;
}
