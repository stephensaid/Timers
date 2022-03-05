import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'extensions.dart';

List<Color> colors = [
  Colors.red,
  Colors.pink,
  Colors.purple,
  Colors.deepPurple,
  Colors.indigo,
  Colors.blue,
  Colors.lightBlue,
  Colors.cyan,
  Colors.teal,
  Colors.green,
  Colors.lightGreen,
  Colors.lime,
  Colors.yellow,
  Colors.amber,
  Colors.orange,
  Colors.deepOrange,
  Colors.brown,
  Colors.grey,
  Colors.blueGrey,
];

final defaultPrimaryColor = colors[18];

/// provides the currently selected theme, saves changed theme preferences to disk
class ThemeController extends ChangeNotifier {
  static const themePrefKey = 'theme';
  static const themeColorPrefKey = 'themeColor';

  ThemeController(this._prefs) {
    // load theme from preferences on initialization
    _currentTheme = _prefs.getString(themePrefKey) ?? 'light';
    String? color = _prefs.getString(themeColorPrefKey);
    _currentThemeColor =
        (color == null) ? defaultPrimaryColor : color.toString().toColor();
  }

  final SharedPreferences _prefs;
  late String _currentTheme;
  late Color _currentThemeColor;

  /// get the current theme
  String get currentTheme => _currentTheme;

  /// get the current theme color
  Color get currentThemeColor => _currentThemeColor;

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

  /// get the controller from any page of your app
  static ThemeController of(BuildContext context) {
    final provider =
        context.dependOnInheritedWidgetOfExactType<ThemeControllerProvider>()
            as ThemeControllerProvider;
    return provider.controller;
  }
}

/// provides the theme controller to any page of your app
class ThemeControllerProvider extends InheritedWidget {
  const ThemeControllerProvider(
      {Key? key, required this.controller, required Widget child})
      : super(key: key, child: child);

  final ThemeController controller;

  @override
  bool updateShouldNotify(ThemeControllerProvider oldWidget) =>
      controller != oldWidget.controller;
}

class ChangeThemeButtonWidget extends StatelessWidget {
  const ChangeThemeButtonWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Switch.adaptive(
      value:
          (ThemeController.of(context).currentTheme == 'light') ? false : true,
      onChanged: (value) {
        // thanks to the inherited widget, we can access the theme controller from any page
        (value)
            ? ThemeController.of(context).setTheme('dark')
            : ThemeController.of(context).setTheme('light');
      },
    );
  }
}

class GetColorDialog extends StatelessWidget {
  const GetColorDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    late Color themeColor;

    return AlertDialog(
      title: const Text('Select a color'),
      content: SingleChildScrollView(
        child: BlockPicker(
          pickerColor: ThemeController.of(context).currentThemeColor,
          onColorChanged: (color) => themeColor = color,
        ),
      ),
      actions: [
        TextButton(
          child: const Text('CANCEL'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        TextButton(
          child: const Text("CONFIRM"),
          onPressed: () {
            Navigator.of(context).pop();
            ThemeController.of(context).setThemeColor(themeColor);
          },
        ),
      ],
    );
  }
}

myThemes(BuildContext context, String theme, Color themeColor) {
  switch (theme) {
    case "darkTheme":
      return ThemeData.dark().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: themeColor,
        ),
        // textTheme: Typography().englishLike.copyWith(
        //       displayLarge: const TextStyle(fontFamily: 'Nunito'),
        //       displayMedium: const TextStyle(fontFamily: 'Nunito'),
        //       displaySmall: const TextStyle(fontFamily: 'Nunito'),
        //       headlineLarge: const TextStyle(fontFamily: 'Nunito'),
        //       headlineMedium: const TextStyle(fontFamily: 'Nunito'),
        //       headlineSmall: const TextStyle(fontFamily: 'Nunito'),
        //       titleLarge: const TextStyle(fontFamily: 'Nunito'),
        //       titleMedium: const TextStyle(fontFamily: 'Nunito'),
        //       titleSmall: const TextStyle(fontFamily: 'Nunito'),
        //       bodyLarge: const TextStyle(
        //         fontFamily: 'Nunito',
        //         fontSize: 15,
        //       ),
        //       bodyMedium: const TextStyle(fontFamily: 'Nunito'),
        //       bodySmall: const TextStyle(fontFamily: 'Nunito'),
        //       labelLarge: const TextStyle(fontFamily: 'Nunito'),
        //       labelMedium: const TextStyle(fontFamily: 'Nunito'),
        //       labelSmall: const TextStyle(fontFamily: 'Nunito'),
        //     ),
        iconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.onBackground,
        ),
        listTileTheme: ListTileThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5.0),
            // side: const BorderSide(width: 0),
          ),
          iconColor: Theme.of(context).colorScheme.onBackground,
          // iconColor: darkOnSurface,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderSide: BorderSide(
              style: BorderStyle.solid,
              color: Theme.of(context).colorScheme.onBackground,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          floatingLabelStyle:
              TextStyle(color: Theme.of(context).colorScheme.onBackground),
          iconColor: Theme.of(context).colorScheme.onBackground,
        ),
        textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(primary: Colors.white60)),
      );
    case "lightTheme":
    default:
      return ThemeData.light().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: themeColor,
        ),
        // primaryTextTheme: Typography().englishLike.copyWith(
        //       displayLarge: const TextStyle(fontFamily: 'Nunito'),
        //       displayMedium: const TextStyle(fontFamily: 'Nunito'),
        //       displaySmall: const TextStyle(fontFamily: 'Nunito'),
        //       headlineLarge: const TextStyle(fontFamily: 'Nunito'),
        //       headlineMedium: TextStyle(
        //         fontFamily: 'Nunito',
        //         color: Theme.of(context).colorScheme.onBackground,
        //       ),
        //       headlineSmall: TextStyle(
        //         fontFamily: 'Nunito',
        //         color: Theme.of(context).colorScheme.onSurface,
        //       ),
        //       titleLarge: const TextStyle(fontFamily: 'Nunito'),
        //       titleMedium: const TextStyle(fontFamily: 'Nunito'),
        //       titleSmall: const TextStyle(fontFamily: 'Nunito'),
        //       bodyLarge: TextStyle(
        //         fontFamily: 'Nunito',
        //         color: Theme.of(context).colorScheme.onSurface,
        //         fontSize: 15,
        //       ),
        //       bodyMedium: TextStyle(
        //         fontFamily: 'Nunito',
        //         color: Theme.of(context).colorScheme.onSurface,
        //       ),
        //       bodySmall: TextStyle(
        //         fontFamily: 'Nunito',
        //         color: Theme.of(context).colorScheme.onSurface,
        //       ),
        //       labelLarge: const TextStyle(fontFamily: 'Nunito'),
        //       labelMedium: const TextStyle(fontFamily: 'Nunito'),
        //       labelSmall: const TextStyle(fontFamily: 'Nunito'),
        //     ),
        inputDecorationTheme: InputDecorationTheme(
          // counterStyle: const TextStyle(color: Colors.cyan),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: BorderSide(
              style: BorderStyle.solid,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        listTileTheme: ListTileThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5.0),
            side: BorderSide(
              color: Theme.of(context).colorScheme.primary,
              width: 0.5,
            ),
          ),
        ),
      );
  }
}
