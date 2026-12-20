import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/theme/theme_provider.dart';
import 'core/theme/themes.dart';
import 'services/storage/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsStore();
  await settings.load();
  runApp(
    MultiProvider(
      providers: [
        Provider<SettingsStore>.value(value: settings),
        ChangeNotifierProvider(create: (_) => ThemeProvider(settings.themeId)),
      ],
      child: const OpenGoApp(),
    ),
  );
}
