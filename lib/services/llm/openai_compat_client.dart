import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/message.dart';
import '../../models/provider_config.dart';
import 'llm_client.dart';

/// Talks to any OpenAI-compatible /chat/completions endpoint with SSE
/// streaming (OpenAI, DeepSeek, Moonshot, Ollama, one-api gateways...).
class OpenAiCompatClient implements LlmClient {
  @override
  final ProviderConfig config;
  http.Client? _client;

  OpenAiCompatClient(this.config);

  @override
  void cancel() => _client?.close();

  @override
  Future<String> chat(
    List<Message> history, {
    required TokenStream onToken,
    String systemPrompt = '',
  }) async {
    _client = http.Client();
    final wire = <Map<String, String>>[
      if (systemPrompt.isNotEmpty) {'role': 'system', 'content': systemPrompt},
      ...history
          .where((m) => m.role != MessageRole.tool)
          .map((m) => m.toWire()),
    ];
    final base = config.baseUrl.replaceAll(RegExp(r'/+$'), '');
    final req = http.Request('POST', Uri.parse('$base/chat/completions'))
      ..headers.addAll({
        'Content-Type': 'application/json',
        if (config.apiKey.isNotEmpty)
          'Authorization': 'Bearer ${config.apiKey}',
      })
      ..body = jsonEncode({
        'model': config.model,
        'messages': wire,
        'temperature': config.temperature,
        'max_tokens': config.maxTokens,
        'stream': true,
      });

    final reply = StringBuffer();
    final parser = SseParser((payload) {
      try {
        final evt = jsonDecode(payload) as Map<String, dynamic>;
        final choices = evt['choices'] as List<dynamic>?;
        final piece = ((choices?.first as Map<String, dynamic>?)?['delta']
                as Map<String, dynamic>?)?['content'] as String?;
        if (piece != null && piece.isNotEmpty) {
          reply.write(piece);
          onToken(piece);
        }
      } catch (_) {/* tolerate keep-alive noise */}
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
