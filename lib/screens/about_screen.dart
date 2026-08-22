import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/providers.dart';

/// About screen — brand + description from the admin-controlled config.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('About', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Center(
            child: Text('🍥', style: TextStyle(fontSize: 48)),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              config?.name ?? 'OTAKUDESK',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 1.2),
            ),
          ),
          if (config?.tagline?.isNotEmpty == true) ...[
            const SizedBox(height: 6),
            Center(child: Text(config!.tagline!, style: TextStyle(color: Colors.grey.shade500))),
          ],
          const SizedBox(height: 20),
          if (config?.description?.isNotEmpty == true)
            Text(config!.description!, textAlign: TextAlign.center, style: const TextStyle(height: 1.5)),
          const SizedBox(height: 28),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.sync_alt),
                  title: Text('Always in sync'),
                  subtitle: Text('Content is managed from the OTAKUDESK website admin panel.'),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.favorite_border),
                  title: Text('No account needed'),
                  subtitle: Text('Favorites and history are stored privately on your device.'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.movie_filter_outlined),
                  title: const Text('Metadata sources'),
                  subtitle: const Text('AniList & MyAnimeList (Jikan) — legal public metadata.'),
                  onTap: () async {
                    final uri = Uri.tryParse('https://anilist.co');
                    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Center(
            child: Text(
              'Made with ♥ for the anime community.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
