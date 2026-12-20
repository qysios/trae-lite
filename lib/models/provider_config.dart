enum ApiFlavor { openaiCompat, anthropic }

class ProviderConfig {
  String id;
  String name;
  String baseUrl;
  String apiKey;
  String model;
  ApiFlavor flavor;
  double temperature;
  int maxTokens;

  ProviderConfig({
    required this.id,
    required this.name,
    required this.baseUrl,
    this.apiKey = '',
    required this.model,
    this.flavor = ApiFlavor.openaiCompat,
    this.temperature = 0.7,
    this.maxTokens = 4096,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'baseUrl': baseUrl,
        // NOTE: on-device storage only; never commit real keys.
        'apiKey': apiKey,
        'model': model,
        'flavor': flavor.name,
        'temperature': temperature,
        'maxTokens': maxTokens,
      };

  factory ProviderConfig.fromJson(Map<String, dynamic> j) => ProviderConfig(
        id: j['id'] as String,
        name: j['name'] as String? ?? '未命名',
        baseUrl: j['baseUrl'] as String? ?? '',
        apiKey: j['apiKey'] as String? ?? '',
        model: j['model'] as String? ?? 'gpt-4o-mini',
        flavor: (j['flavor'] as String? ?? 'openaiCompat') == 'anthropic'
            ? ApiFlavor.anthropic
            : ApiFlavor.openaiCompat,
        temperature: (j['temperature'] as num?)?.toDouble() ?? 0.7,
        maxTokens: j['maxTokens'] as int? ?? 4096,
      );

  static ProviderConfig defaultProvider() => ProviderConfig(
        id: 'default',
        name: '默认 OpenAI 兼容',
        baseUrl: 'https://api.openai.com/v1',
        model: 'gpt-4o-mini',
      );
}
