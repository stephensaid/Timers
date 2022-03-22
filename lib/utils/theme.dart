import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:timers/utils/extensions.dart';

import 'app_preferences.dart';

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

class ChangeThemeButtonWidget extends StatelessWidget {
  const ChangeThemeButtonWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Switch.adaptive(
      value:
          (AppPreferences.of(context).currentTheme == 'light') ? false : true,
      onChanged: (value) {
        // thanks to the inherited widget, we can access the theme controller from any page
        (value)
            ? AppPreferences.of(context).setTheme('dark')
            : AppPreferences.of(context).setTheme('light');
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
          pickerColor: AppPreferences.of(context).currentThemeColor,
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
            AppPreferences.of(context).setThemeColor(themeColor);
            Navigator.of(context).pop();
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
          onSurface: Colors.white,
          surface: "#242424".toColor(),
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
          onSurface: Colors.grey.shade900,
        ),
        // textTheme: Typography().englishLike.copyWith(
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
