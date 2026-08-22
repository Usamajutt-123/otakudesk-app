import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/library_item.dart';
import '../providers/library_providers.dart';
import '../widgets/common.dart';
import '../widgets/library_item_card.dart';
import 'anime_detail_screen.dart';
import 'manga_detail_screen.dart';

/// Library: Favorites + History (all local, no accounts).
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Library', style: TextStyle(fontWeight: FontWeight.w800)),
          bottom: const TabBar(tabs: [Tab(text: 'Favorites'), Tab(text: 'History')]),
        ),
        body: const TabBarView(children: [_FavoritesTab(), _HistoryTab()]),
      ),
    );
  }
}

void _open(BuildContext context, LibraryItem item) {
  if (item.isAnime) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => AnimeDetailScreen(slug: item.slug)));
  } else {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => MangaDetailScreen(slug: item.slug)));
  }
}

class _FavoritesTab extends ConsumerWidget {
  const _FavoritesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(favoritesProvider);
    if (items.isEmpty) {
      return const EmptyView(message: 'No favorites yet. Tap the ♥ on any anime or manga.', icon: Icons.favorite_border);
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final item = items[i];
        return LibraryItemCard(
          item: item,
          onTap: () => _open(context, item),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, size: 20),
            onPressed: () => ref.read(favoritesProvider.notifier).remove(item),
          ),
        );
      },
    );
  }
}

class _HistoryTab extends ConsumerWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(historyProvider);
    if (items.isEmpty) {
      return const EmptyView(message: 'Nothing watched yet.', icon: Icons.history);
    }
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => ref.read(historyProvider.notifier).clear(),
            icon: const Icon(Icons.delete_sweep_outlined, size: 18),
            label: const Text('Clear history'),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final item = items[i];
              return LibraryItemCard(
                item: item,
                onTap: () => _open(context, item),
                trailing: IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => ref.read(historyProvider.notifier).remove(item),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
