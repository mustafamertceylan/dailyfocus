import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'skin.dart';

/// Görünüm tercihleri. Kullanıcı değiştirene kadar aynı kalır.
class Settings extends ChangeNotifier {
  Settings(this._prefs)
    : _mode =
          ThemeMode.values.asNameMap()[_prefs.getString(_modeKey)] ??
          ThemeMode.system,
      _style =
          AppStyle.values.asNameMap()[_prefs.getString(_styleKey)] ??
          AppStyle.ajanda;

  static const _modeKey = 'themeMode';
  static const _styleKey = 'appStyle';

  final SharedPreferences _prefs;
  ThemeMode _mode;
  AppStyle _style;

  ThemeMode get mode => _mode;
  AppStyle get style => _style;

  set mode(ThemeMode value) {
    _mode = value;
    _prefs.setString(_modeKey, value.name);
    notifyListeners();
  }

  set style(AppStyle value) {
    _style = value;
    _prefs.setString(_styleKey, value.name);
    notifyListeners();
  }
}
