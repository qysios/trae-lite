import 'dart:async';

import '../../models/agent_task.dart';
import '../../models/message.dart';
import '../llm/llm_client.dart';
import '../storage/settings_store.dart';

/// Orchestrates sub-agent tasks: fan out prompts to the configured LLM,
/// collect outputs, report progress. Milestone 2 adds per-task model
/// routing and tool access inside sub-agents.
class SubagentService {
  final SettingsStore settings;
  final Map<String, AgentTask> _tasks = {};
  final _changed = StreamController<void>.broadcast();

  SubagentService(this.settings);

  Stream<void> get onChange => _changed.stream;
  List<AgentTask> get tasks =>
      _tasks.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  AgentTask spawn(String prompt) {
    final t = AgentTask(prompt: prompt, model: settings.active.model);
    _tasks[t.id] = t;
    _changed.add(null);
    _run(t);
    return t;
  }

  Future<void> _run(AgentTask t) async {
    t.status = TaskStatus.running;
    _changed.add(null);
    try {
      final client = LlmClient.forConfig(settings.active);
      final out = await client.chat(
        [Message(role: MessageRole.user, content: t.prompt)],
        onToken: (_) {},
        systemPrompt: '你是 OpenGo 的子代理，独立完成任务并输出结果。',
      );
      t.output = out;
      t.status = TaskStatus.done;
    } catch (e) {
      t.output = '失败: $e';
      t.status = TaskStatus.failed;
    }
    _changed.add(null);
  }
}
