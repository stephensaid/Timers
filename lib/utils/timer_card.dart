import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timers/utils/app_preferences.dart';

String printDuration(Duration duration) {
  String twoDigits(int n) => n.toString().padLeft(2, "0");

  if (duration.inMinutes < 60) {
    return "${duration.inMinutes.toString()} m";
  }
  return "${duration.inHours}h ${twoDigits(duration.inMinutes.remainder(60))}";
}

getMyIcon(timer, Color color) {
  if (timer.image == "") {
    return SizedBox(
      height: 100,
      width: 100,
      child: Icon(
        Icons.image,
        size: 50,
        color: color,
      ),
    );
  } else {
    return SizedBox(
      width: 100,
      height: 100,
      child: kIsWeb
          ? Image.network(
              (timer.image),
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            )
          : Image.file(
              File(timer.image),
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            ),
    );
  }
}

getContainerDecoration(context, Color color) {
  int style = AppPreferences.of(context).containerStyle;

  switch (style) {
    case 2:
      // Style 2. coloured container
      return BoxDecoration(color: lighten(color, 0.17));
    default:
      // Style 1. underlined container
      return BoxDecoration(
          border: Border(
        bottom: BorderSide(width: 8.0, color: color),
      ));
  }
}

// ranges from 0.0 to 1.0

Color darken(Color color, [double amount = .1]) {
  assert(amount >= 0 && amount <= 1);

  final hsl = HSLColor.fromColor(color);
  final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));

  return hslDark.toColor();
}

Color lighten(Color color, [double amount = .1]) {
  assert(amount >= 0 && amount <= 1);

  final hsl = HSLColor.fromColor(color);
  final hslLight = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));

  return hslLight.toColor();
}
