import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/provider_config.dart';

/// App settings: provider list + active ids + theme choice.
class SettingsStore {
  static const _kProviders = 'opengo.providers';
  static const _kActiveProvider = 'opengo.activeProvider';
  static const _kTheme = 'opengo.theme';
  static const _kTtsEnabled = 'opengo.tts';

  List<ProviderConfig> providers = [ProviderConfig.defaultProvider()];
  String activeProviderId = 'default';
  String themeId = 'ocean';
  bool ttsEnabled = false;

  ProviderConfig get active {
    return providers.firstWhere(
      (p) => p.id == activeProviderId,
      orElse: () => providers.first,
    );
  }

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kProviders);
    if (raw != null) {
      try {
        providers = (jsonDecode(raw) as List<dynamic>)
            .map((e) => ProviderConfig.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }
    activeProviderId = sp.getString(_kActiveProvider) ?? activeProviderId;
    themeId = sp.getString(_kTheme) ?? themeId;
    ttsEnabled = sp.getBool(_kTtsEnabled) ?? ttsEnabled;
  }

  Future<void> save() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
        _kProviders, jsonEncode(providers.map((p) => p.toJson()).toList()));
    await sp.setString(_kActiveProvider, activeProviderId);
    await sp.setString(_kTheme, themeId);
    await sp.setBool(_kTtsEnabled, ttsEnabled);
  }
}
