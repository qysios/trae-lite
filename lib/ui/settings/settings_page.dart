import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/themes.dart';
import '../../models/provider_config.dart';
import '../../services/storage/settings_store.dart';
import '../files/file_browser_page.dart';
import '../plugins/plugin_page.dart';
import 'provider_edit_page.dart';

/// Settings: providers, theme, tools entries.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsStore>();
    final tp = context.watch<ThemeProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        children: [
          const _SectionTitle('模型接入'),
          for (final p in settings.providers)
            ListTile(
              leading: const Icon(Icons.cloud_outlined),
              title: Text(p.name),
              subtitle: Text('${p.model} · ${p.baseUrl}'),
              trailing: settings.activeProviderId == p.id
                  ? const Chip(label: Text('使用中'))
                  : null,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ProviderEditPage(config: p),
              )),
            ),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('添加供应商'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ProviderEditPage(
                config: ProviderConfig(
                  id: 'p_${DateTime.now().millisecondsSinceEpoch}',
                  name: '',
                  baseUrl: '',
                  model: '',
                ),
                isNew: true,
              ),
            )),
          ),
          const _SectionTitle('外观'),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: const Text('主题'),
            trailing: DropdownButton<String>(
              value: tp.theme.id,
              items: kThemes
                  .map((t) => DropdownMenuItem(value: t.id, child: Text(t.name)))
                  .toList(),
              onChanged: (v) async {
                if (v != null) {
                  tp.setTheme(v);
                  settings.themeId = v;
                  await settings.save();
                }
              },
            ),
          ),
          const _SectionTitle('工具'),
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: const Text('文件管理'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const FileBrowserPage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.extension_outlined),
            title: const Text('插件'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PluginPage()),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.record_voice_over_outlined),
            title: const Text('回复自动朗读'),
            value: settings.ttsEnabled,
            onChanged: (v) async {
              settings.ttsEnabled = v;
              await settings.save();
            },
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String label;
  const _SectionTitle(this.label);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
        child: Text(label,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: Theme.of(context).colorScheme.primary)),
      );
}
