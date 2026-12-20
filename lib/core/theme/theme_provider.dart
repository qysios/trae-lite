import 'package:flutter/material.dart';

import 'themes.dart';

/// ChangeNotifier exposing the active theme to MaterialApp.
class ThemeProvider extends ChangeNotifier {
  String _themeId;
  ThemeProvider(this._themeId);

  OpenGoTheme get theme => themeById(_themeId);

  void setTheme(String id) {
    if (id == _themeId) return;
    _themeId = id;
    notifyListeners();
  }
}
