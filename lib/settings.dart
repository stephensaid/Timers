// TODO: Always On Screen - https://stackoverflow.com/questions/49684463/how-to-keep-application-awake-in-flutter
// TODO: Follow theme from device option - dark/light
// TODO: Set Alarm setting
// TODO: Notifications if screen is off and alarm goes off

import 'package:flutter/material.dart';
import 'package:timers/utils/theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => SSettingsState();
}

class SSettingsState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: buildSettings(),
    );
  }

  buildSettings() {
    return ListView(children: [
      GestureDetector(
        key: UniqueKey(),
        onTap: () {
          showDialog(
            context: context,
            builder: (BuildContext context) => const GetColorDialog(),
          );
        },
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 24.0, horizontal: 24.0),
          child: Expanded(
            child: Text("Change theme color"),
          ),
        ),
      ),
      const Divider(),
    ]);
  }
}
