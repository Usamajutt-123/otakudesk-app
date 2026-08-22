import 'package:flutter/material.dart';

import '../models/catalog.dart';
import 'catalog_cards.dart';

/// A homepage section: title + subtitle + horizontal list of cards, with an
/// optional "See all" action.
class SectionList extends StatelessWidget {
  const SectionList({
    super.key,
    required this.section,
    this.onItemTap,
    this.onSeeAll,
  });

  final HomeSection section;
  final void Function(dynamic item)? onItemTap;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final items = section.items.where((e) => e is Anime || e is Manga).toList();
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      section.title ?? section.key ?? 'Section',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    if (section.subtitle != null && section.subtitle!.isNotEmpty)
                      Text(
                        section.subtitle!,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                      ),
                  ],
                ),
              ),
              if (onSeeAll != null)
                TextButton(onPressed: onSeeAll, child: const Text('See all')),
            ],
          ),
        ),
        SizedBox(
          height: 236,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final item = items[i];
              return SectionItemCard(
                item: item,
                onTap: onItemTap == null ? null : () => onItemTap!(item),
              );
            },
          ),
        ),
      ],
    );
  }
}
