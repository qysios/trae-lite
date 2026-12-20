enum TaskStatus { queued, running, done, failed }

/// A sub-agent task spawned by the orchestrator (like dsh-go 子代理).
class AgentTask {
  final String id;
  final String prompt;
  final String model;
  TaskStatus status;
  String output;
  final DateTime createdAt;

  AgentTask({
    String? id,
    required this.prompt,
    this.model = '',
    this.status = TaskStatus.queued,
    this.output = '',
    DateTime? createdAt,
  })  : id = id ?? 't_${DateTime.now().microsecondsSinceEpoch}',
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'prompt': prompt,
        'model': model,
        'status': status.name,
        'output': output,
      };
}
