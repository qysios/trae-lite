import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../models/chat_session.dart';
import '../../models/message.dart';
import '../../services/llm/llm_client.dart';
import '../../services/storage/settings_store.dart';
import '../terminal/terminal_page.dart';
import 'input_bar.dart';
import 'message_bubble.dart';

/// Main chat screen with streaming replies and a quick terminal entry.
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});
  @override
  State<ChatPage> createState() => ChatPageState();
}

class ChatPageState extends State<ChatPage> {
  ChatSession? _session;
  LlmClient? _client;
  bool _busy = false;

  ChatSession _newSession() {
    final settings = context.read<SettingsStore>();
    final s = ChatSession(providerId: settings.activeProviderId);
    _client = LlmClient.forConfig(settings.active);
    return s;
  }

  void openSession(ChatSession s) {
    setState(() {
      _session = s;
      final settings = context.read<SettingsStore>();
      _client = LlmClient.forConfig(settings.active);
    });
  }

  Future<void> _send(String text) async {
    final session = _session;
    if (session == null || _busy || text.trim().isEmpty) return;
    setState(() {
      _busy = true;
      session.messages.add(Message(role: MessageRole.user, content: text));
      session.messages.add(
        Message(role: MessageRole.assistant, content: '', streaming: true),
      );
    });
    final streaming = session.messages.last;
    try {
      final history = session.messages
          .where((m) => m != streaming && m.content.isNotEmpty)
          .toList();
      await _client!.chat(
        history,
        systemPrompt: session.systemPrompt,
        onToken: (piece) => setState(() => streaming.content += piece),
      );
      streaming.streaming = false;
      final first = session.messages.first.content;
      session.title = first.length > 24 ? first.substring(0, 24) : first;
    } catch (e) {
      setState(() {
        streaming.streaming = false;
        streaming.content = '⚠️ 请求失败: $e';
      });
    } finally {
      session.touch();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final msgs = _session?.messages ?? const <Message>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(_session?.title ?? AppInfo.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.terminal),
            tooltip: '本地终端',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const TerminalPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_comment_outlined),
            tooltip: '新对话',
            onPressed: () => setState(() => _session = _newSession()),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: msgs.isEmpty
                ? _EmptyHint(onPick: _send)
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(12),
                    itemCount: msgs.length,
                    itemBuilder: (_, i) {
                      final m = msgs[msgs.length - 1 - i];
                      return MessageBubble(message: m);
                    },
                  ),
          ),
          InputBar(
            enabled: !_busy,
            onSend: _send,
          ),
        ],
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final ValueChanged<String> onPick;
  const _EmptyHint({required this.onPick});

  static const _suggests = [
    '帮我写一个 bash 脚本批量重命名文件',
    '用 Dart 实现一个 SSE 解析器',
    '总结这段文字的要点',
  ];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('开始新对话', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: _suggests
                .map((s) => ActionChip(
                      label: Text(s, style: const TextStyle(fontSize: 12)),
                      onPressed: () => onPick(s),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}
