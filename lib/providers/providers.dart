import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_config.dart';
import '../models/catalog.dart';
import '../services/api_client.dart';
import '../services/api_repository.dart';
import 'library_providers.dart';

/// The API client, built once at startup from the resolved base URL.
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient.create();
});

final apiRepositoryProvider = Provider<ApiRepository>((ref) {
  return ApiRepository(ref.watch(apiClientProvider));
});

/// Admin-controlled app configuration (brand, theme, announcement, ads).
final appConfigProvider = FutureProvider<AppConfig>((ref) async {
  return ref.watch(apiRepositoryProvider).fetchAppConfig();
});

/// Resolved [ThemeMode] — user preference first, then admin default.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final pref = ref.watch(themePreferenceProvider);
  final config = ref.watch(appConfigProvider).value;
  final adminDefault = config?.defaultTheme ?? 'dark';
  switch (pref) {
    case 'dark':
      return ThemeMode.dark;
    case 'light':
      return ThemeMode.light;
    case 'system':
      return ThemeMode.system;
    default: // 'auto'
      return adminDefault == 'light' ? ThemeMode.light : ThemeMode.dark;
  }
});

/// Homepage (hero + admin-controlled sections).
final homeProvider = FutureProvider<Home>((ref) async {
  return ref.watch(apiRepositoryProvider).fetchHome();
});

final genresProvider = FutureProvider<List<TaxonomyEntry>>((ref) async {
  return ref.watch(apiRepositoryProvider).fetchGenres();
});

final studiosProvider = FutureProvider<List<TaxonomyEntry>>((ref) async {
  return ref.watch(apiRepositoryProvider).fetchStudios();
});

final animeDetailProvider =
    FutureProvider.family<AnimeDetail, String>((ref, slug) async {
  return ref.watch(apiRepositoryProvider).fetchAnimeDetail(slug);
});

final mangaDetailProvider =
    FutureProvider.family<MangaDetail, String>((ref, slug) async {
  return ref.watch(apiRepositoryProvider).fetchMangaDetail(slug);
});

/// Instant search, keyed by the raw query (auto-disposed).
final searchProvider = FutureProvider.autoDispose
    .family<({List<Anime> anime, List<Manga> manga}), String>((ref, q) async {
  if (q.trim().isEmpty) return (anime: const <Anime>[], manga: const <Manga>[]);
  return ref.watch(apiRepositoryProvider).search(q);
});
