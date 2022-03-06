import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';
import 'extensions.dart';

/// provides the currently selected theme, saves changed theme preferences to disk
class AppPreferences extends ChangeNotifier {
  static const themePrefKey = 'theme';
  static const themeColorPrefKey = 'themeColor';
  static const alwaysOnPrefKey = 'alwaysOn';

  AppPreferences(this._prefs) {
    // load theme from preferences on initialization
    _currentTheme = _prefs.getString(themePrefKey) ?? 'light';

    // String? color = _prefs.getString(themeColorPrefKey);
    _currentThemeColor = (_prefs.getString(themeColorPrefKey) == null)
        ? defaultPrimaryColor
        : _prefs.getString(themeColorPrefKey).toString().toColor();

    _alwaysOn = _prefs.getBool(alwaysOnPrefKey) ?? false;
  }

  final SharedPreferences _prefs;
  late String _currentTheme;
  late Color _currentThemeColor;
  late bool _alwaysOn;

  /// get the current theme
  String get currentTheme => _currentTheme;

  /// get the current theme color
  Color get currentThemeColor => _currentThemeColor;

  /// get Always On bool
  bool get alwaysOn => _alwaysOn;

  void setTheme(String theme) {
    _currentTheme = theme;

    // notify the app that the theme was changed
    notifyListeners();

    // store updated theme on disk
    _prefs.setString(themePrefKey, theme);
  }

  void setThemeColor(Color themeColor) {
    _currentThemeColor = themeColor;

    // notify the app that the theme was changed
    notifyListeners();

    // store updated theme on disk
    _prefs.setString(themeColorPrefKey, themeColor.value.toRadixString(16));
  }

  void setAlwaysOn(bool alwaysOn) {
    _alwaysOn = alwaysOn;
    _prefs.setBool(alwaysOnPrefKey, alwaysOn);
  }

  /// get the controller from any page of your app
  static AppPreferences of(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<AppPreferencesProvider>()
            as AppPreferencesProvider;
    return provider.controller;
  }
}

/// provides the theme controller to any page of your app
class AppPreferencesProvider extends InheritedWidget {
  const AppPreferencesProvider(
      {Key? key, required this.controller, required Widget child})
      : super(key: key, child: child);

  final AppPreferences controller;

  @override
  bool updateShouldNotify(AppPreferencesProvider oldWidget) =>
      controller != oldWidget.controller;
}
