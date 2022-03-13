import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock/wakelock.dart';

import 'extensions.dart';

/// provides the currently selected theme, saves changed theme preferences to disk
class AppPreferences extends ChangeNotifier {
  static const themePrefKey = 'theme';
  static const themeColorPrefKey = 'themeColor';
  static const alwaysOnPrefKey = 'alwaysOn';
  static const autoStopAlarmPrefKey = 'autoStopAlarm';
  static const showIntroPrefKey = 'showIntro';
  static const containerStylePrefKey = 'containerStyle';

  final SharedPreferences _prefs;
  late String _currentTheme;
  late Color _currentThemeColor;
  late bool _alwaysOn;
  late bool _autoStopAlarm;
  late bool _showIntro;
  late int _containerStyle;

  AppPreferences(this._prefs) {
    // load theme from preferences on initialization
    _currentTheme = _prefs.getString(themePrefKey) ?? 'light';

    _currentThemeColor = (_prefs.getString(themeColorPrefKey) == null)
        ? Colors.blue
        : _prefs.getString(themeColorPrefKey).toString().toColor();

    _alwaysOn = _prefs.getBool(alwaysOnPrefKey) ?? false;

    _autoStopAlarm = _prefs.getBool(autoStopAlarmPrefKey) ?? true;

    _showIntro = _prefs.getBool(showIntroPrefKey) ?? true;

    _containerStyle = _prefs.getInt(containerStylePrefKey) ?? 1;
  }

  /// get the current theme
  String get currentTheme => _currentTheme;

  /// get the current theme color
  Color get currentThemeColor => _currentThemeColor;

  /// get Always On bool
  bool get alwaysOn => _alwaysOn;

  bool get autoStopAlarm => _autoStopAlarm;

  bool get showIntro => _showIntro;

  int get containerStyle => _containerStyle;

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
    Wakelock.toggle(enable: alwaysOn);
  }

  void setAutoStopAlarm(bool autoStopAlarm) {
    _autoStopAlarm = autoStopAlarm;
    _prefs.setBool(autoStopAlarmPrefKey, autoStopAlarm);
  }

  void setShowIntro(bool showIntro) {
    _showIntro = showIntro;
    _prefs.setBool(showIntroPrefKey, showIntro);
  }

  void setContainerStyle(int containerStyle) {
    _containerStyle = containerStyle;
    _prefs.setInt(containerStylePrefKey, containerStyle);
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
