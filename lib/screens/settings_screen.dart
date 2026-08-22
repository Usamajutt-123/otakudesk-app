import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../providers/library_providers.dart';
import '../providers/providers.dart';
import '../services/local_store.dart';
import 'about_screen.dart';

/// Settings: theme, backend URL, and links. Theme + URL changes apply
/// immediately and persist locally.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: LocalStore.instance.apiBaseUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(appConfigProvider).value;
    final themePref = ref.watch(themePreferenceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (config != null) ...[
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
              leading: const Icon(Icons.apps_outlined),
              title: Text(config.name),
              subtitle: Text(config.tagline ?? ''),
            ),
            const SizedBox(height: 12),
          ],
          const _SectionTitle('Appearance'),
          RadioListTile<String>(
            value: 'auto',
            groupValue: themePref,
            title: const Text('Auto (follow site default)'),
            onChanged: (v) => ref.read(themePreferenceProvider.notifier).set(v!),
          ),
          RadioListTile<String>(
            value: 'system',
            groupValue: themePref,
            title: const Text('System'),
            onChanged: (v) => ref.read(themePreferenceProvider.notifier).set(v!),
          ),
          RadioListTile<String>(
            value: 'dark',
            groupValue: themePref,
            title: const Text('Dark'),
            onChanged: (v) => ref.read(themePreferenceProvider.notifier).set(v!),
          ),
          RadioListTile<String>(
            value: 'light',
            groupValue: themePref,
            title: const Text('Light'),
            onChanged: (v) => ref.read(themePreferenceProvider.notifier).set(v!),
          ),
          const SizedBox(height: 16),
          const _SectionTitle('Backend'),
          TextField(
            controller: _urlController,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'API base URL',
              hintText: AppConfig.defaultApiBaseUrl,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: () async {
                await LocalStore.instance.setApiBaseUrl(_urlController.text.trim());
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Saved — restart the app to apply.')),
                );
              },
              child: const Text('Save URL'),
            ),
          ),
          const SizedBox(height: 16),
          const _SectionTitle('About'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About OTAKUDESK'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AboutScreen())),
          ),
          if (config != null && _hasSocial(config)) ...[
            const SizedBox(height: 8),
            const _SectionTitle('Follow us'),
            if (config.social.twitter?.isNotEmpty == true) _socialTile(context, 'Twitter / X', config.social.twitter!),
            if (config.social.youtube?.isNotEmpty == true) _socialTile(context, 'YouTube', config.social.youtube!),
            if (config.social.instagram?.isNotEmpty == true) _socialTile(context, 'Instagram', config.social.instagram!),
            if (config.social.discord?.isNotEmpty == true) _socialTile(context, 'Discord', config.social.discord!),
          ],
          if (config != null && config.copyright?.isNotEmpty == true) ...[
            const SizedBox(height: 24),
            Center(child: Text(config.copyright!, style: TextStyle(color: Colors.grey.shade500, fontSize: 12))),
          ],
          const SizedBox(height: 8),
          const Center(child: Text('Version 1.0.0', style: TextStyle(color: Colors.grey.shade500, fontSize: 12))),
        ],
      ),
    );
  }

  bool _hasSocial(dynamic config) =>
      (config.social.twitter?.isNotEmpty == true) ||
      (config.social.youtube?.isNotEmpty == true) ||
      (config.social.instagram?.isNotEmpty == true) ||
      (config.social.discord?.isNotEmpty == true);

  Widget _socialTile(BuildContext context, String label, String url) {
    return ListTile(
      leading: const Icon(Icons.open_in_new, size: 18),
      title: Text(label),
      onTap: () async {
        final uri = Uri.tryParse(url);
        if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.grey.shade500, letterSpacing: 0.5)),
    );
  }
}
