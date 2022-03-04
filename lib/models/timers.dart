import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timers/utils/extensions.dart';

//https://www.bezkoder.com/dart-flutter-parse-json-string-array-to-object-list/
//   String title;
//   Duration duration;
//   String image;
//   String color;

// https://docs.flutter.dev/cookbook/persistence/reading-writing-files
class TimerStorage {
  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();

    return directory.path;
  }

  Future<String> get _localImagePath async {
    String directory = await _localPath;
    directory += "/images";
    bool directoryExists = await Directory(directory).exists();

    if (!directoryExists) {
      Directory(directory).createSync();
    }

    return Directory(directory).path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/timers.txt');
  }

  Future<File> saveImage(File sourceFile) async {
    String path = await _localImagePath;

    try {
      return await sourceFile.rename('$path/${basename(sourceFile.path)}');
    } catch (e) {
      return await sourceFile.copy('$path/${basename(sourceFile.path)}');
    }
  }

  Future<void> deleteImage(File sourceFile) async {
    try {
      sourceFile.delete();
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
    }
  }

  Future<List<MyTimer>> readTimerJson() async {
    try {
      final file = await _localFile;

      // Read the file
      String contents = await file.readAsString();

      List<MyTimer> timers = [];
      var jsonResponse = jsonDecode(contents);

      for (var t in jsonResponse) {
        MyTimer timer = MyTimer(
          t['title'],
          Duration(minutes: t['duration']),
          t['image'],
          t['color'].toString().toColor(),
          t['foreColor'].toString().toColor(),
        );
        timers.add(timer);
      }

      return timers;
    } catch (e) {
      // If encountering an error, return 0
      return [];
    }
  }

  writeTimerJson(List contents) async {
    final file = await _localFile;
    // Write the file
    file.writeAsString(json.encode(contents));
  }
}

class MyTimer {
  late String title;
  late Duration duration;
  late String image;
  late Color color;
  late Color foreColor;

  MyTimer(
    this.title,
    this.duration,
    this.image,
    this.color,
    this.foreColor,
  );

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = <String, dynamic>{};
    map['title'] = title;
    map['duration'] = duration.inMinutes;
    map['image'] = image;
    map['color'] = colorToString(color);
    map['foreColor'] = colorToString(foreColor);
    return map;
  }

  colorToString(color) {
    return color.toString().substring(10, 16);
  }
}

class RunningTimer {
  late String title;
  late Duration duration;
  late String image;
  late Color color;
  late DateTime startTime;
  late Color foreColor;

  RunningTimer(
    this.title,
    this.duration,
    this.image,
    this.color,
    this.startTime,
    this.foreColor,
  );
}
