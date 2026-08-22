import '../models/app_config.dart';
import '../models/catalog.dart';
import 'api_client.dart';

/// Typed access to the OTAKUDESK public API. Every method returns parsed
/// models and throws [ApiException] on failure.
class ApiRepository {
  ApiRepository(this._client);

  final ApiClient _client;

  Future<AppConfig> fetchAppConfig() async {
    final data = await _client.get('/app');
    final app = data['app'];
    return AppConfig.fromJson(app is Map ? Map<String, dynamic>.from(app) : const {});
  }

  Future<Home> fetchHome() async {
    final data = await _client.get('/home');
    return Home.fromJson(data is Map ? Map<String, dynamic>.from(data) : const {});
  }

  Future<PagedResult<Anime>> fetchAnime({
    int page = 1,
    int limit = 24,
    String? sort,
    String? type,
    String? status,
    String? genre,
    String? studio,
    int? year,
    String? season,
    String? q,
    String? dub,
  }) async {
    final data = await _client.get('/anime', query: {
      if (page != 1) 'page': page,
      if (limit != 24) 'limit': limit,
      if (sort != null) 'sort': sort,
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (genre != null) 'genre': genre,
      if (studio != null) 'studio': studio,
      if (year != null) 'year': year,
      if (season != null) 'season': season,
      if (q != null && q.isNotEmpty) 'q': q,
      if (dub != null) 'dub': dub,
    });
    return _paged(data, Anime.fromJson);
  }

  Future<AnimeDetail> fetchAnimeDetail(String slug) async {
    final data = await _client.get('/anime/$slug');
    final anime = data['anime'];
    return AnimeDetail.fromJson(anime is Map ? Map<String, dynamic>.from(anime) : const {});
  }

  Future<PagedResult<Manga>> fetchManga({
    int page = 1,
    int limit = 24,
    String? sort,
    String? type,
    String? status,
    String? genre,
    int? year,
    String? q,
  }) async {
    final data = await _client.get('/manga', query: {
      if (page != 1) 'page': page,
      if (limit != 24) 'limit': limit,
      if (sort != null) 'sort': sort,
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (genre != null) 'genre': genre,
      if (year != null) 'year': year,
      if (q != null && q.isNotEmpty) 'q': q,
    });
    return _paged(data, Manga.fromJson);
  }

  Future<MangaDetail> fetchMangaDetail(String slug) async {
    final data = await _client.get('/manga/$slug');
    final manga = data['manga'];
    return MangaDetail.fromJson(manga is Map ? Map<String, dynamic>.from(manga) : const {});
  }

  Future<List<TaxonomyEntry>> fetchGenres() async {
    final data = await _client.get('/genres');
    final list = data['genres'];
    if (list is List) {
      return list.whereType<Map>().map((e) => TaxonomyEntry.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return const [];
  }

  Future<List<TaxonomyEntry>> fetchStudios() async {
    final data = await _client.get('/studios');
    final list = data['studios'];
    if (list is List) {
      return list.whereType<Map>().map((e) => TaxonomyEntry.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return const [];
  }

  Future<({List<Anime> anime, List<Manga> manga})> search(String q) async {
    final data = await _client.get('/search', query: {'q': q});
    List<Anime> anime = const [];
    List<Manga> manga = const [];
    if (data['anime'] is List) {
      anime = (data['anime'] as List).whereType<Map>().map((e) => Anime.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    if (data['manga'] is List) {
      manga = (data['manga'] as List).whereType<Map>().map((e) => Manga.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return (anime: anime, manga: manga);
  }

  PagedResult<T> _paged<T>(Map<String, dynamic> data, T Function(Map<String, dynamic>) fromJson) {
    final items = data['items'];
    final parsed = <T>[];
    if (items is List) {
      for (final e in items.whereType<Map>()) {
        parsed.add(fromJson(Map<String, dynamic>.from(e)));
      }
    }
    return PagedResult<T>(
      items: parsed,
      total: data['total'] is num ? (data['total'] as num).toInt() : 0,
      page: data['page'] is num ? (data['page'] as num).toInt() : 1,
      limit: data['limit'] is num ? (data['limit'] as num).toInt() : 24,
      pages: data['pages'] is num ? (data['pages'] as num).toInt() : 1,
    );
  }
}
