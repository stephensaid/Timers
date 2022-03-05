import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'extensions.dart';

/// provides the currently selected theme, saves changed theme preferences to disk
class ThemeController extends ChangeNotifier {
  static const themePrefKey = 'theme';

  ThemeController(this._prefs) {
    // load theme from preferences on initialization
    _currentTheme = _prefs.getString(themePrefKey) ?? 'light';
  }

  final SharedPreferences _prefs;
  late String _currentTheme;

  /// get the current theme
  String get currentTheme => _currentTheme;

  void setTheme(String theme) {
    _currentTheme = theme;

    // notify the app that the theme was changed
    notifyListeners();

    // store updated theme on disk
    _prefs.setString(themePrefKey, theme);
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

//Theme.of(context).colorScheme.secondary,
myThemes(BuildContext context, String theme) {
  Color darkOnSurface = "e0e3e3".toColor();

  switch (theme) {
    case "darkTheme":
      return ThemeData.dark().copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 12, 181, 187),
          onSurface: darkOnSurface,
          onBackground: "e0e3e3".toColor(),
        ),
        iconTheme: IconThemeData(
          color: darkOnSurface,
          // size: 20.0,
        ),
        listTileTheme: ListTileThemeData(
          tileColor: Colors.black12,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5.0),
            // side: const BorderSide(width: 0),
          ),
          // iconColor: Theme.of(context).colorScheme.onSurface,
          iconColor: darkOnSurface,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            // borderRadius: BorderRadius.circular(5),
            borderSide: BorderSide(
              style: BorderStyle.solid,
              color: darkOnSurface,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(primary: Colors.white60)),
      );
    case "lightTheme":
    default:
      return ThemeData.light().copyWith(
          // textTheme: _basicTextTheme(base.textTheme),
          // sliderTheme: _basicSliderTheme(context),

          // inputDecorationTheme: InputDecorationTheme(
          //   border: OutlineInputBorder(
          //     borderRadius: BorderRadius.circular(5),
          //     borderSide: const BorderSide(
          //       style: BorderStyle.solid,
          //       color: Colors.green,
          //     ),
          //   ),
          // ),

          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color.fromARGB(255, 12, 181, 187),
            // primary: const Color(0xffb71b1b),
            // secondary: const Color(0xfffff59d),
            // onSecondary: const Color(0xff212121),
          ),
          listTileTheme: ListTileThemeData(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5.0),
              side: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 0.5,
              ),
            ),
          )
          // iconTheme: const IconThemeData(
          //     color: Colors.white,
          //     size: 20.0,
          //     ),
          // indicatorColor: Colors.amber,
          // scaffoldBackgroundColor: Colors.white,
          // backgroundColor: Colors.grey.shade100,
          // tabBarTheme: base.tabBarTheme.copyWith(
          //   labelColor: Colors.red.shade800,
          //   unselectedLabelColor: Colors.grey.shade500,
          // ),
          );
  }
}

class MyThemes2 {
  static final darkTheme = ThemeData.dark().copyWith(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.cyan,
    ),
    iconTheme: const IconThemeData(
      color: Colors.white,
      // size: 20.0,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: Colors.grey[400],
    ),
  );

  // TextTheme _basicTextTheme(TextTheme base) {
  //   return base.copyWith(
  //       /*
  //      *  TextTheme class
  //      *  https://api.flutter.dev/flutter/material/TextTheme-class.html#constructors
  //      *
  //      *  FontWeight.w100: 'Thin',
  //      *  FontWeight.w200: 'ExtraLight',
  //      *  FontWeight.w300: 'Light',
  //      *  FontWeight.w400: 'Regular',
  //      *  FontWeight.w500: 'Medium',
  //      *  FontWeight.w600: 'SemiBold',
  //      *  FontWeight.w700: 'Bold',
  //      *  FontWeight.w800: 'ExtraBold',
  //      *  FontWeight.w900: 'Black',
  //      *
  //      */
  //       // headlineLarge: base.headlineLarge!.copyWith(
  //       //   // fontFamily: 'Merriweather',
  //       //   fontSize: 32.0,
  //       //   // fontWeight: FontWeight.w700,
  //       //   color: Colors.black,
  //       // ),
  //       // titleLarge: base.titleLarge!.copyWith(
  //       //     // fontFamily: 'Merriweather',
  //       //     ),
  //       // titleMedium: base.titleMedium!.copyWith(
  //       //     // fontFamily: 'Merriweather',
  //       //     ),
  //       // titleSmall: base.titleSmall!.copyWith(
  //       //     // fontFamily: 'Merriweather',
  //       //     ),
  //       );
  // }

  // SliderThemeData _basicSliderTheme(context) {
  //   return SliderTheme.of(context).copyWith(
  //       // activeTrackColor: Colors.red[900],
  //       // inactiveTrackColor: Colors.red[100],
  //       // trackShape: const RoundedRectSliderTrackShape(),
  //       // trackHeight: 6.0,
  //       // thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12.0),
  //       // thumbColor: Colors.redAccent,
  //       // overlayColor: Colors.red.withAlpha(32),
  //       // overlayShape: const RoundSliderOverlayShape(overlayRadius: 28.0),
  //       // tickMarkShape: const RoundSliderTickMarkShape(),
  //       // activeTickMarkColor: Colors.red[700],
  //       // inactiveTickMarkColor: Colors.red[100],
  //       // valueIndicatorShape: const PaddleSliderValueIndicatorShape(),
  //       // valueIndicatorColor: Colors.redAccent,
  //       // valueIndicatorTextStyle: const TextStyle(color: Colors.white),
  //       );
  // }

  static final lightTheme = ThemeData.light().copyWith(
      // textTheme: _basicTextTheme(base.textTheme),
      // sliderTheme: _basicSliderTheme(context),

      // inputDecorationTheme: InputDecorationTheme(
      //   border: OutlineInputBorder(
      //     borderRadius: BorderRadius.circular(5),
      //     borderSide: const BorderSide(
      //       style: BorderStyle.solid,
      //       color: Colors.green,
      //     ),
      //   ),
      // ),

      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.orange,
        // primary: const Color(0xffb71b1b),
        // secondary: const Color(0xfffff59d),
        // onSecondary: const Color(0xff212121),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5.0),
          side: const BorderSide(
            width: 0.5,
          ),
        ),
      )
      // iconTheme: const IconThemeData(
      //     color: Colors.white,
      //     size: 20.0,
      //     ),
      // indicatorColor: Colors.amber,
      // scaffoldBackgroundColor: Colors.white,
      // backgroundColor: Colors.grey.shade100,
      // tabBarTheme: base.tabBarTheme.copyWith(
      //   labelColor: Colors.red.shade800,
      //   unselectedLabelColor: Colors.grey.shade500,
      // ),
      );
}
