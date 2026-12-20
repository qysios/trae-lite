import 'package:flutter/material.dart';

import '../../services/plugin/plugin_manager.dart';

/// Installed plugins list with enable toggles and JSON install entry.
class PluginPage extends StatefulWidget {
  const PluginPage({super.key});
  @override
  State<PluginPage> createState() => _PluginPageState();
}

class _PluginPageState extends State<PluginPage> {
  final _mgr = PluginManager();

  @override
  void initState() {
    super.initState();
    _mgr.scan().then((_) => mounted && setState(() {}));
  }

  Future<void> _installDialog() async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('安装插件（manifest.json）'),
        content: TextField(
          controller: ctrl,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: '{"id":"demo","name":"示例","version":"0.1.0","slots":["chatMenu"]}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _mgr.installFromJson(ctrl.text);
                setState(() {});
              } catch (_) {}
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('安装'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plugins = _mgr.all;
    return Scaffold(
      appBar: AppBar(
        title: const Text('插件'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _installDialog),
        ],
      ),
      body: plugins.isEmpty
          ? const Center(child: Text('尚未安装插件'))
          : ListView(
              children: plugins
                  .map((p) => SwitchListTile(
                        secondary: const Icon(Icons.extension),
                        title: Text(p.name),
                        subtitle: Text('v${p.version} · ${p.slots.join(", ")}'),
                        value: p.enabled,
                        onChanged: (v) async {
                          await _mgr.setEnabled(p.id, v);
                          setState(() {});
                        },
                      ))
                  .toList(),
            ),
    );
  }
}
