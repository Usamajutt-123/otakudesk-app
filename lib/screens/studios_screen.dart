import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/paged_controller.dart';
import '../providers/providers.dart';
import '../widgets/common.dart';
import 'anime_list_screen.dart';

/// Browse all studios (tap → anime by that studio).
class StudiosScreen extends ConsumerWidget {
  const StudiosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studios = ref.watch(studiosProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Studios', style: TextStyle(fontWeight: FontWeight.w800))),
      body: studios.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(message: _friendly(e), onRetry: () => ref.invalidate(studiosProvider)),
        data: (list) => list.isEmpty
            ? const EmptyView(message: 'No studios available.')
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final s = list[i];
                  return ListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    leading: const Icon(Icons.business_outlined),
                    title: Text(s.name ?? s.slug ?? ''),
                    trailing: s.animeCount != null
                        ? Text(formatCount(s.animeCount), style: TextStyle(color: Colors.grey.shade500, fontSize: 12))
                        : null,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => AnimeListScreen(
                        title: s.name ?? s.slug ?? 'Studio',
                        query: AnimeQuery(studio: s.name),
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
