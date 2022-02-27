import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

String printDuration(Duration duration) {
  String twoDigits(int n) => n.toString().padLeft(2, "0");

  if (duration.inMinutes < 60) {
    return "${duration.inMinutes.toString()} m";
  }
  return "${duration.inHours}h ${twoDigits(duration.inMinutes.remainder(60))}";
}

getMyIcon(timer) {
  if (timer.image == "") {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: SizedBox(
        height: 100,
        width: 100,
        child: Icon(Icons.image,
            size: 50,
            color:
                useWhiteForeground(timer.color) ? Colors.white : Colors.black),
      ),
    );
  } else {
    return SizedBox(
      width: 100,
      height: 100,
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(10.0),
          topLeft: Radius.circular(10.0),
        ),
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
      ),
    );
  }
}
