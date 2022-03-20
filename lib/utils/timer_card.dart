import 'package:flutter/material.dart';

String printDuration(Duration duration) {
  String twoDigits(int n) => n.toString().padLeft(2, "0");

  if (duration.inMinutes < 60) {
    return "${duration.inMinutes.toString()} m";
  }
  return "${duration.inHours}h ${twoDigits(duration.inMinutes.remainder(60))}";
}

getMyIcon(timer, Color color) {
  return SizedBox(
    height: 100,
    width: 100,
    child: Icon(
      Icons.image,
      size: 50,
      color: color,
    ),
  );
}

getContainerDecoration(Color color) {
  return BoxDecoration(
    color: color,
    // border: Border(
    //   bottom: BorderSide(width: 8.0, color: color),
    // ),
  );
}
