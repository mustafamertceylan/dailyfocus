import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'skin.dart';

/// Görünüm tercihleri ve son yedek zamanı. Kullanıcı değiştirene kadar aynı kalır.
class Settings extends ChangeNotifier {
  Settings(this._prefs)
    : _mode =
          ThemeMode.values.asNameMap()[_prefs.getString(_modeKey)] ??
          ThemeMode.system,
      _style =
          AppStyle.values.asNameMap()[_prefs.getString(_styleKey)] ??
          AppStyle.ajanda,
      _lastBackup = DateTime.tryParse(_prefs.getString(_lastBackupKey) ?? '');

  static const _modeKey = 'themeMode';
  static const _styleKey = 'appStyle';
  static const _lastBackupKey = 'lastBackup';

  final SharedPreferences _prefs;
  ThemeMode _mode;
  AppStyle _style;
  DateTime? _lastBackup;

  ThemeMode get mode => _mode;
  AppStyle get style => _style;

  /// Kullanıcının kaydettiği son yedeğin zamanı.
  DateTime? get lastBackup => _lastBackup;

  set lastBackup(DateTime? value) {
    if (value == null) return;
    _lastBackup = value;
    _prefs.setString(_lastBackupKey, value.toIso8601String());
    notifyListeners();
  }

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
