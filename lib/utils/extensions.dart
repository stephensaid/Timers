import 'package:flutter/material.dart';

import 'app_preferences.dart';

/// A widget that upon tap attempts to hide the keyboard.
class KeyboardHider extends StatelessWidget {
  /// Creates a widget that on tap, hides the keyboard.
  const KeyboardHider({
    required this.child,
    Key? key,
  }) : super(key: key);

  /// The widget below this widget in the tree.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusScope.of(context).unfocus(),
      child: child,
    );
  }
}

extension ColorExtension on String {
  toColor() {
    var hexColor = replaceAll("#", "");
    if (hexColor.length == 6) {
      hexColor = "FF" + hexColor;
    }
    if (hexColor.length == 8) {
      return Color(int.parse("0x$hexColor"));
    }
  }
}

containerStyle(context) => AppPreferences.of(context).containerStyle;

getTextColor(containerStyle, context) {
  Color color;
  switch (containerStyle) {
    case 2:
      color = Colors.black;
      break;
    default:
      color = Theme.of(context).colorScheme.onSurface;
  }
  return color;
}

// https://www.kindacode.com/article/ways-to-format-datetime-in-flutter/
simplyFormat(DateTime time) {
  String hour = time.hour.toString();

  // Add "0" on the left if minute is from 1 to 9
  String minute = time.minute.toString().padLeft(2, '0');

  return "$hour:$minute";
}
