import 'dart:convert';

enum MessageRole { system, user, assistant, tool }

MessageRole roleFrom(String s) => MessageRole.values.firstWhere(
      (r) => r.name == s,
      orElse: () => MessageRole.user,
    );

class Message {
  final String id;
  MessageRole role;
  String content;
  final DateTime createdAt;
  /// Streaming flag: true while tokens are still arriving.
  bool streaming;
  /// Optional tool/agent metadata (name of called tool, plugin id, ...).
  String? meta;

  Message({
    String? id,
    required this.role,
    required this.content,
    DateTime? createdAt,
    this.streaming = false,
    this.meta,
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role.name,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
        'meta': meta,
      };

  factory Message.fromJson(Map<String, dynamic> j) => Message(
        id: j['id'] as String?,
        role: roleFrom(j['role'] as String? ?? 'user'),
        content: j['content'] as String? ?? '',
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ??
            DateTime.now(),
        meta: j['meta'] as String?,
      );

  /// OpenAI-compatible wire format.
  Map<String, String> toWire() => {'role': role.name, 'content': content};

  String encode() => jsonEncode(toJson());
  static Message decode(String raw) =>
      Message.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}
