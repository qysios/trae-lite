import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opengo/models/message.dart';
import 'package:opengo/models/provider_config.dart';
import 'package:opengo/services/llm/llm_client.dart';
import 'package:opengo/services/llm/openai_compat_client.dart';

void main() {
  test('OpenAI-compatible client reassembles SSE stream', () async {
    final server = await HttpServer.bind('127.0.0.1', 0);
    server.listen((req) async {
      req.response.bufferOutput = false;
      req.response.headers.contentType =
          ContentType('text', 'event-stream', charset: 'utf-8');
      for (final piece in ['你', '好', '，', '世界']) {
        req.response.add(utf8.encode(
            'data: ${jsonEncode({"choices": [{"delta": {"content": piece}}]})}\n\n'));
        await req.response.flush();
      }
      req.response.add(utf8.encode('data: [DONE]\n\n'));
      await req.response.close();
    });

    final cfg = ProviderConfig(
      id: 't',
      name: 'mock',
      baseUrl: 'http://127.0.0.1:${server.port}',
      model: 'test-model',
    );
    final client = LlmClient.forConfig(cfg);
    expect(client, isA<OpenAiCompatClient>());

    final tokens = <String>[];
    final reply = await client.chat(
      [Message(role: MessageRole.user, content: 'hi')],
      onToken: tokens.add,
    );
    expect(reply, '你好，世界');
    expect(tokens, ['你', '好', '，', '世界']);
    server.close();
  });

  test('SseParser buffers partial lines', () async {
    final data = <String>[];
    final p = SseParser(data.add);
    p.feed('data: {"a":1}\n');       // complete line
    p.feed('data: {"b":2}\n\ndata: {"c":3}\ndata: {"d":4}');
    expect(data, ['{"a":1}', '{"b":2}', '{"c":3}']); // partial kept buffered
    p.feed('\n');
    expect(data.last, '{"d":4}');
  });
}
