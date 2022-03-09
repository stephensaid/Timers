import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

String printDuration(Duration duration) {
  String twoDigits(int n) => n.toString().padLeft(2, "0");

  if (duration.inMinutes < 60) {
    return "${duration.inMinutes.toString()} m";
  }
  return "${duration.inHours}h ${twoDigits(duration.inMinutes.remainder(60))}";
}

getMyIcon(timer, context) {
  if (timer.image == "") {
    return SizedBox(
      height: 100,
      width: 100,
      child: Icon(
        Icons.image,
        size: 50,
        color: Theme.of(context).colorScheme.onSurface,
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

getContainerDecoration(Color color) {
  // TODO: return two styles of cards
  // 1. coloured container - we could also select a shade
  // return BoxDecoration(color: color);

  // 2. underlined container
  return BoxDecoration(
      border: Border(
    bottom: BorderSide(width: 8.0, color: color),
  ));
}
