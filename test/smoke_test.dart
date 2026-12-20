import 'package:flutter_test/flutter_test.dart';
import 'package:opengo/models/chat_session.dart';
import 'package:opengo/models/message.dart';
import 'package:opengo/models/provider_config.dart';

void main() {
  test('message JSON roundtrip', () {
    final m = Message(role: MessageRole.assistant, content: 'hello');
    final back = Message.decode(m.encode());
    expect(back.content, 'hello');
    expect(back.role, MessageRole.assistant);
  });

  test('session JSON roundtrip', () {
    final s = ChatSession(title: '测试')
      ..messages.add(Message(role: MessageRole.user, content: 'hi'));
    final back = ChatSession.fromJson(s.toJson());
    expect(back.title, '测试');
    expect(back.messages.first.content, 'hi');
  });

  test('provider default', () {
    final p = ProviderConfig.defaultProvider();
    expect(p.id, 'default');
    expect(p.flavor, ApiFlavor.openaiCompat);
  });
}
