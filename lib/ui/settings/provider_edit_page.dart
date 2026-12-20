import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/provider_config.dart';
import '../../services/storage/settings_store.dart';

/// Add / edit a provider (baseUrl, key, model, flavor, sampling).
class ProviderEditPage extends StatefulWidget {
  final ProviderConfig config;
  final bool isNew;
  const ProviderEditPage({super.key, required this.config, this.isNew = false});

  @override
  State<ProviderEditPage> createState() => _ProviderEditPageState();
}

class _ProviderEditPageState extends State<ProviderEditPage> {
  late final _name = TextEditingController(text: widget.config.name);
  late final _url = TextEditingController(text: widget.config.baseUrl);
  late final _key = TextEditingController(text: widget.config.apiKey);
  late final _model = TextEditingController(text: widget.config.model);

  @override
  Widget build(BuildContext context) {
    final c = widget.config;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isNew ? '添加供应商' : '编辑供应商'),
        actions: [
          TextButton(
            onPressed: () async {
              c.name = _name.text.isEmpty ? '未命名' : _name.text;
              c.baseUrl = _url.text;
              c.apiKey = _key.text;
              c.model = _model.text;
              final settings = context.read<SettingsStore>();
              if (widget.isNew && !settings.providers.contains(c)) {
                settings.providers.add(c);
                settings.activeProviderId = c.id;
              }
              await settings.save();
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('保存'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _name, decoration: const InputDecoration(labelText: '名称')),
          const SizedBox(height: 12),
          TextField(controller: _url, decoration: const InputDecoration(labelText: 'Base URL', hintText: 'https://api.openai.com/v1')),
          const SizedBox(height: 12),
          TextField(controller: _key, obscureText: true, decoration: const InputDecoration(labelText: 'API Key（仅存本机）')),
          const SizedBox(height: 12),
          TextField(controller: _model, decoration: const InputDecoration(labelText: '模型名')),
          const SizedBox(height: 12),
          DropdownButtonFormField<ApiFlavor>(
            value: c.flavor,
            decoration: const InputDecoration(labelText: '协议'),
            items: const [
              DropdownMenuItem(value: ApiFlavor.openaiCompat, child: Text('OpenAI 兼容')),
              DropdownMenuItem(value: ApiFlavor.anthropic, child: Text('Anthropic')),
            ],
            onChanged: (v) => setState(() => c.flavor = v ?? c.flavor),
          ),
        ],
      ),
    );
  }
}
