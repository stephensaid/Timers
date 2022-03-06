// TODO: Set Alarm setting
// TODO: Choose alarm sound
// TODO: Notifications if screen is off and alarm goes off

import 'package:flutter/material.dart';

import 'utils/app_preferences.dart';
import 'utils/theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => SSettingsState();
}

class SSettingsState extends State<SettingsPage> {
  late Color _currentThemeColor;
  late bool _alwaysOn = false;
  late bool _autoStopAlarm = true;

  @override
  Widget build(BuildContext context) {
    _currentThemeColor = AppPreferences.of(context).currentThemeColor;
    _alwaysOn = AppPreferences.of(context).alwaysOn;
    _autoStopAlarm = AppPreferences.of(context).autoStopAlarm;

    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: buildSettings(),
    );
  }

  buildSettings() {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: ListView(
        children: [
          GestureDetector(
            key: UniqueKey(),
            onTap: () async {
              await showDialog(
                context: context,
                builder: (BuildContext context) => const GetColorDialog(),
              );
              setState(() {
                _currentThemeColor =
                    AppPreferences.of(context).currentThemeColor;
              });
            },
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: 8.0, horizontal: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Expanded(child: Text("Change theme color")),
                  Container(
                    height: 40.0,
                    width: 40.0,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentThemeColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
          Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 8.0, horizontal: 24.0),
            child: Row(
              children: [
                const Expanded(child: Text("Screen always on")),
                Switch.adaptive(
                    value: _alwaysOn,
                    onChanged: (value) {
                      AppPreferences.of(context).setAlwaysOn(value);
                      setState(() {
                        _alwaysOn = value;
                      });
                    })
              ],
            ),
          ),
          const Divider(),
          Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 8.0, horizontal: 24.0),
            child: Row(
              children: [
                const Expanded(child: Text("Auto stop alarm")),
                Switch.adaptive(
                    value: _autoStopAlarm,
                    onChanged: (value) {
                      AppPreferences.of(context).setAutoStopAlarm(value);
                      setState(() {
                        _autoStopAlarm = value;
                      });
                    })
              ],
            ),
          ),
          
        ],
      ),
    );
  }
}
