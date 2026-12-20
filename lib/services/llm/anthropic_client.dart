import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/message.dart';
import '../../models/provider_config.dart';
import 'llm_client.dart';

/// Anthropic Messages API with SSE streaming.
class AnthropicClient implements LlmClient {
  @override
  final ProviderConfig config;
  http.Client? _client;

  AnthropicClient(this.config);

  @override
  void cancel() => _client?.close();

  @override
  Future<String> chat(
    List<Message> history, {
    required TokenStream onToken,
    String systemPrompt = '',
  }) async {
    _client = http.Client();
    final wire = history
        .where((m) =>
            m.role == MessageRole.user || m.role == MessageRole.assistant)
        .map((m) => {'role': m.role.name, 'content': m.content})
        .toList();
    final base = config.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final req = http.Request('POST', Uri.parse('$base/messages'))
      ..headers.addAll({
        'Content-Type': 'application/json',
        'x-api-key': config.apiKey,
        'anthropic-version': '2023-06-01',
      })
      ..body = jsonEncode({
        'model': config.model,
        'max_tokens': config.maxTokens,
        if (systemPrompt.isNotEmpty) 'system': systemPrompt,
        'messages': wire,
        'stream': true,
      });

    final reply = StringBuffer();
    final parser = SseParser((payload) {
      try {
        final evt = jsonDecode(payload) as Map<String, dynamic>;
        if (evt['type'] == 'content_block_delta') {
          final piece =
              ((evt['delta'] as Map<String, dynamic>?)?['text']) as String?;
          if (piece != null && piece.isNotEmpty) {
            reply.write(piece);
            onToken(piece);
          }
        }
      } catch (_) {}
    });

    final resp = await _client!.send(req);
    if (resp.statusCode != 200) {
      final body = await resp.stream.bytesToString();
      throw Exception('API ${resp.statusCode}: $body');
    }
    await resp.stream
        .transform(utf8.decoder)
        .listen(parser.feed, cancelOnError: true)
        .asFuture<void>();
    return reply.toString();
  }
}
