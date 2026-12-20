import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/plugin_manifest.dart';

/// Loads local plugins from `<documents>/plugins/<id>/manifest.json`.
/// Each plugin may ship `main.js` (executed by a JS runtime in a later
/// milestone) and declare which UI slots it occupies.
class PluginManager {
  final Map<String, PluginManifest> _plugins = {};
  static const _kDisabled = 'opengo.disabledPlugins';

  List<PluginManifest> get all => _plugins.values.toList();
  List<PluginManifest> forSlot(String slot) => _plugins.values
      .where((p) => p.enabled && p.slots.contains(slot))
      .toList();

  Future<void> scan() async {
    _plugins.clear();
    final sp = await SharedPreferences.getInstance();
    final disabled = sp.getStringList(_kDisabled) ?? [];
    try {
      final base = await getApplicationDocumentsDirectory();
      final dir = Directory('${base.path}/plugins');
      if (!dir.existsSync()) return;
      await for (final sub in dir.list()) {
        if (sub is! Directory) continue;
        final mf = File('${sub.path}/manifest.json');
        if (!mf.existsSync()) continue;
        try {
          final m = PluginManifest.fromJson(
            jsonDecode(mf.readAsStringSync()) as Map<String, dynamic>,
          );
          _plugins[m.id] =
              m.copyWith(enabled: !disabled.contains(m.id));
        } catch (_) {/* skip malformed plugin */}
      }
    } catch (_) {}
  }

  Future<void> setEnabled(String id, bool enabled) async {
    final p = _plugins[id];
    if (p != null) _plugins[id] = p.copyWith(enabled: enabled);
    final sp = await SharedPreferences.getInstance();
    final disabled = sp.getStringList(_kDisabled) ?? [];
    if (!enabled && !disabled.contains(id)) disabled.add(id);
    if (enabled) disabled.remove(id);
    await sp.setStringList(_kDisabled, disabled);
  }

  Future<void> installFromJson(String manifestJson) async {
    final m = PluginManifest.fromJson(
      jsonDecode(manifestJson) as Map<String, dynamic>,
    );
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/plugins/${m.id}');
    await dir.create(recursive: true);
    await File('${dir.path}/manifest.json').writeAsString(manifestJson);
    await scan();
  }
}

extension _Copy on PluginManifest {
  PluginManifest copyWith({bool? enabled}) => PluginManifest(
        id: id,
        name: name,
        version: version,
        description: description,
        slots: slots,
        enabled: enabled ?? this.enabled,
      );
}
