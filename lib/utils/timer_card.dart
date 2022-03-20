import 'package:flutter/material.dart';

String printDuration(Duration duration) {
  String twoDigits(int n) => n.toString().padLeft(2, "0");

  // if (duration.inMinutes < 60) {
  //   return "${duration.inMinutes.toString()} m";
  // }

  // return "${duration.inHours}h ${twoDigits(duration.inMinutes.remainder(60))}";
  return "${duration.inHours}:${twoDigits(duration.inMinutes.remainder(60))}:${twoDigits(duration.inSeconds.remainder(60))}";
}

getContainerDecoration(Color color) {
  return BoxDecoration(
    color: color,
    // border: Border(
    //   bottom: BorderSide(width: 8.0, color: color),
    // ),
  );
}
