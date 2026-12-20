import 'dart:async';

import '../../models/message.dart';
import '../../models/provider_config.dart';
import 'anthropic_client.dart';
import 'openai_compat_client.dart';

/// Streaming callback: receives each incremental token.
typedef TokenStream = void Function(String delta);

/// Common interface every provider client implements.
abstract class LlmClient {
  ProviderConfig get config;

  /// Sends the conversation and streams assistant tokens back.
  /// Returns the fully assembled reply once the stream completes.
  Future<String> chat(
    List<Message> history, {
    required TokenStream onToken,
    String systemPrompt = '',
  });

  /// Abort the in-flight request.
  void cancel();

  static LlmClient forConfig(ProviderConfig c) {
    switch (c.flavor) {
      case ApiFlavor.anthropic:
        return AnthropicClient(c);
      case ApiFlavor.openaiCompat:
        return OpenAiCompatClient(c);
    }
  }
}

/// Minimal, dependency-free SSE parser shared by both clients.
class SseParser {
  final void Function(String data) onData;
  final StringBuffer _buf = StringBuffer();

  SseParser(this.onData);

  void feed(String chunk) {
    _buf.write(chunk);
    final text = _buf.toString();
    final lines = text.split('\n');
    _buf.clear();
    // The trailing segment may be an incomplete line: keep it buffered.
    for (var i = 0; i < lines.length - 1; i++) {
      final line = lines[i].trimRight();
      if (line.startsWith('data:')) {
        final payload = line.substring(5).trim();
        if (payload.isNotEmpty && payload != '[DONE]') onData(payload);
      }
    }
    _buf.write(lines.last);
  }
}
