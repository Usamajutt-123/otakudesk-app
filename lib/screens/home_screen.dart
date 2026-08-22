import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/catalog.dart';
import '../models/library_item.dart';
import '../providers/library_providers.dart';
import '../providers/paged_controller.dart';
import '../providers/providers.dart';
import '../widgets/common.dart';
import '../widgets/hero_carousel.dart';
import '../widgets/library_item_card.dart';
import '../widgets/section_list.dart';
import 'anime_detail_screen.dart';
import 'anime_list_screen.dart';
import 'manga_detail_screen.dart';

/// Home: hero + continue-watching + admin-controlled sections.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _openItem(BuildContext context, dynamic item) {
    if (item is Anime) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => AnimeDetailScreen(slug: item.slug),
      ));
    } else if (item is Manga) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => MangaDetailScreen(slug: item.slug),
      ));
    }
  }

  void _openLibraryItem(BuildContext context, WidgetRef ref, LibraryItem item) {
    // Re-add to history so "continue watching" refreshes, then open detail.
    if (item.isAnime) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => AnimeDetailScreen(slug: item.slug),
      ));
    } else {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => MangaDetailScreen(slug: item.slug),
      ));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider).value;
    final home = ref.watch(homeProvider);
    final history = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          config?.logoText ?? 'OTAKUDESK',
          style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            ref.refresh(homeProvider.future),
            ref.refresh(appConfigProvider.future),
          ]);
        },
        child: home.when(
          loading: () => const LoadingView(),
          error: (e, _) => ListView(
            children: [
              const SizedBox(height: 120),
              ErrorView(message: _friendly(e), onRetry: () => ref.invalidate(homeProvider)),
            ],
          ),
          data: (data) {
            final widgets = <Widget>[];

            if (data.heroSlides.isNotEmpty) {
              widgets.add(const SizedBox(height: 8));
              widgets.add(HeroCarousel(
                slides: data.heroSlides,
                onSlideTap: (a) => _openItem(context, a),
              ));
            }

            // Continue watching (local history)
            if (history.isNotEmpty) {
              widgets.add(Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: const Text('Continue Watching',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ));
              widgets.add(SizedBox(
                height: 96,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.all(16),
                  itemCount: history.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, i) => SizedBox(
                    width: 260,
                    child: LibraryItemCard(
                      item: history[i],
                      onTap: () => _openLibraryItem(context, ref, history[i]),
                    ),
                  ),
                ),
              ));
            }

            // Admin-controlled sections
            for (final section in data.sections) {
              widgets.add(SectionList(
                section: section,
                onItemTap: (item) => _openItem(context, item),
                onSeeAll: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => AnimeListScreen(
                      title: section.title ?? 'Browse',
                      query: AnimeQuery(
                        genre: section.source == 'genre' ? section.sourceValue : null,
                        status: section.source == 'status_ongoing'
                            ? 'ongoing'
                            : section.source == 'status_upcoming'
                                ? 'upcoming'
                                : null,
                        type: section.source == 'type_movie' ? 'Movie' : null,
                        sort: section.source == 'score'
                            ? 'rating'
                            : section.source == 'aired_from'
                                ? 'newest'
                                : section.source == 'updated_at'
                                    ? 'updated'
                                    : 'popularity',
                      ),
                    ),
                  ));
                },
              ));
            }

            if (widgets.isEmpty) {
              return const EmptyView(message: 'Nothing here yet — check back soon.');
            }

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 24),
              children: widgets,
            );
          },
        ),
      ),
    );
  }

  String _friendly(Object e) => e.toString().replaceFirst('Exception: ', '');
}
