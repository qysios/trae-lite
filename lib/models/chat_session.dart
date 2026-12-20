import 'message.dart';

class ChatSession {
  String id;
  String title;
  List<Message> messages;
  DateTime updatedAt;
  /// Provider config id this session is bound to.
  String providerId;
  String systemPrompt;

  ChatSession({
    String? id,
    String? title,
    List<Message>? messages,
    DateTime? updatedAt,
    String? providerId,
    this.systemPrompt = '',
  })  : id = id ?? 's_${DateTime.now().microsecondsSinceEpoch}',
        title = title ?? '新对话',
        messages = messages ?? [],
        updatedAt = updatedAt ?? DateTime.now(),
        providerId = providerId ?? 'default';

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'providerId': providerId,
        'systemPrompt': systemPrompt,
        'updatedAt': updatedAt.toIso8601String(),
        'messages': messages.map((m) => m.toJson()).toList(),
      };

  factory ChatSession.fromJson(Map<String, dynamic> j) => ChatSession(
        id: j['id'] as String?,
        title: j['title'] as String?,
        providerId: j['providerId'] as String?,
        systemPrompt: j['systemPrompt'] as String? ?? '',
        updatedAt: DateTime.tryParse(j['updatedAt'] as String? ?? ''),
        messages: (j['messages'] as List<dynamic>? ?? [])
            .map((m) => Message.fromJson(m as Map<String, dynamic>))
            .toList(),
      );

  void touch() => updatedAt = DateTime.now();
}
