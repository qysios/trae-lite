import 'package:flutter/material.dart';

import '../../services/file/file_service.dart';

/// Workspace file browser: list, view, edit, delete inside app workspace.
class FileBrowserPage extends StatefulWidget {
  const FileBrowserPage({super.key});
  @override
  State<FileBrowserPage> createState() => _FileBrowserPageState();
}

class _FileBrowserPageState extends State<FileBrowserPage> {
  final _svc = FileService();
  String _sub = '';

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FileSystemEntity>>(
      future: _svc.list(_sub),
      builder: (context, snap) {
        final items = snap.data ?? [];
        return Scaffold(
          appBar: AppBar(
            title: Text('文件 / ${_sub.isEmpty ? "." : _sub}'),
            actions: [
              IconButton(
                icon: const Icon(Icons.note_add),
                onPressed: () => _editFile('new_${DateTime.now().millisecondsSinceEpoch % 10000}.txt', ''),
              ),
            ],
          ),
          body: items.isEmpty
              ? const Center(child: Text('空目录'))
              : ListView(
                  children: items.map((e) {
                    final name = e.path.split('/').last;
                    final isDir = e is Directory;
                    final rel = _sub.isEmpty ? name : '$_sub/$name';
                    return ListTile(
                      leading: Icon(isDir ? Icons.folder : Icons.description),
                      title: Text(name),
                      onTap: isDir
                          ? () => setState(() => _sub = rel)
                          : () => _editFile(rel, null),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          await _svc.delete(rel);
                          setState(() {});
                        },
                      ),
                    );
                  }).toList(),
                ),
        );
      },
    );
  }

  Future<void> _editFile(String rel, String? initial) async {
    final content =
        initial ?? await _svc.read(rel);
    final ctrl = TextEditingController(text: content);
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(
          title: Text(rel),
          actions: [
            TextButton(
              onPressed: () async {
                await _svc.write(rel, ctrl.text);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('保存'),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: ctrl,
            maxLines: null,
            expands: true,
            decoration: const InputDecoration(hintText: '文件内容'),
          ),
        ),
      ),
    ));
    setState(() {});
  }
}
