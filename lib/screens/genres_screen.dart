import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/paged_controller.dart';
import '../providers/providers.dart';
import '../widgets/common.dart';
import 'anime_list_screen.dart';

/// Browse all genres (tap → anime filtered by that genre).
class GenresScreen extends ConsumerWidget {
  const GenresScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final genres = ref.watch(genresProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Genres', style: TextStyle(fontWeight: FontWeight.w800))),
      body: genres.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: _friendly(e), onRetry: () => ref.invalidate(genresProvider)),
        data: (list) => list.isEmpty
            ? const EmptyView(message: 'No genres available.')
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final g = list[i];
                  return ListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    leading: const Icon(Icons.category_outlined),
                    title: Text(g.name ?? g.slug ?? ''),
                    trailing: g.animeCount != null
                        ? Text(formatCount(g.animeCount), style: TextStyle(color: Colors.grey.shade500, fontSize: 12))
                        : null,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => AnimeListScreen(
                        title: g.name ?? g.slug ?? 'Genre',
                        query: AnimeQuery(genre: g.slug),
                      ),
                    )),
                  );
                },
              ),
      ),
    );
  }

  String _friendly(Object e) => e.toString().replaceFirst('Exception: ', '');
}
