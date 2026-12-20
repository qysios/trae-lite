import 'package:flutter/material.dart';

import '../../services/storage/session_store.dart';

/// History of chat sessions with swipe-to-delete.
class SessionListPage extends StatefulWidget {
  const SessionListPage({super.key});
  @override
  State<SessionListPage> createState() => _SessionListPageState();
}

class _SessionListPageState extends State<SessionListPage> {
  final _store = SessionStore();

  @override
  void initState() {
    super.initState();
    _store.load().then((_) => mounted && setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final sessions = _store.sessions;
    return Scaffold(
      appBar: AppBar(title: const Text('会话记录')),
      body: sessions.isEmpty
          ? const Center(child: Text('还没有会话'))
          : ListView.builder(
              itemCount: sessions.length,
              itemBuilder: (_, i) {
                final s = sessions[i];
                return Dismissible(
                  key: ValueKey(s.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.redAccent,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                  onDismissed: (_) async {
                    await _store.remove(s.id);
                    setState(() {});
                  },
                  child: ListTile(
                    title: Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${s.messages.length} 条 · ${s.updatedAt}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // Navigate back to chat tab and open this session.
                      // Milestone 2: use a shared navigator state instead.
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('打开「${s.title}」')),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
