/// Manifest of a local plugin. A plugin ships as a folder under
/// `plugins/<id>/` containing `manifest.json` plus optional `main.js`.
class PluginManifest {
  final String id;
  final String name;
  final String version;
  final String description;
  /// Where the plugin injects itself: chatMenu | inputCapsule | statusBar | panel
  final List<String> slots;
  final bool enabled;

  const PluginManifest({
    required this.id,
    required this.name,
    required this.version,
    this.description = '',
    this.slots = const [],
    this.enabled = true,
  });

  factory PluginManifest.fromJson(Map<String, dynamic> j) => PluginManifest(
        id: j['id'] as String,
        name: j['name'] as String? ?? j['id'] as String,
        version: j['version'] as String? ?? '0.0.1',
        description: j['description'] as String? ?? '',
        slots: (j['slots'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        enabled: j['enabled'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'version': version,
        'description': description,
        'slots': slots,
        'enabled': enabled,
      };
}
