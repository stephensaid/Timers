// TODO: Choose alarm sound
// TODO: Notifications if screen is off and alarm goes off
// TODO: Dismiss alarm by waving
// TODO: Clear elapsed timers by hand gesture

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'utils/app_preferences.dart';
import 'utils/theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => SettingsState();
}

class SettingsState extends State<SettingsPage> {
  late Color _currentThemeColor;
  late bool _alwaysOn = false;
  late bool _autoStopAlarm = true;
  late int _containerStyle = 1;

  PackageInfo _packageInfo = PackageInfo(
    appName: 'Unknown',
    packageName: 'Unknown',
    version: 'Unknown',
    buildNumber: 'Unknown',
    buildSignature: 'Unknown',
  );

  @override
  void initState() {
    super.initState();
    _initPackageInfo();
  }

  Future<void> _initPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _packageInfo = info;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appPreferences = AppPreferences.of(context);
    _currentThemeColor = appPreferences.currentThemeColor;
    _alwaysOn = appPreferences.alwaysOn;
    _autoStopAlarm = appPreferences.autoStopAlarm;

    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: buildSettings(),
    );
  }

  buildSettings() {
    final theme = Theme.of(context);

    return Column(
      children: [
        GestureDetector(
          key: UniqueKey(),
          onTap: () async {
            await showDialog(
              context: context,
              builder: (BuildContext context) => const GetColorDialog(),
            );
            setState(() {
              _currentThemeColor = AppPreferences.of(context).currentThemeColor;
            });
          },
          child: Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 24.0, horizontal: 24.0),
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
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 24.0),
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
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 24.0),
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
        const Divider(),
        const Spacer(),
        TextButton(
          onPressed: () async {
            String _url = "https://www.freepik.com/vectors/computer";
            if (!await launch(_url)) throw 'Could not launch $_url';
          },
          child: const Text(
            "Vector images created by macrovector - www.freepik.com",
            style: (TextStyle(fontSize: 11.0)),
          ),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18.0, top: 8.0),
            child: Text(
              "IdeaSoft - version: ${_packageInfo.version.toString()}",
              style: (const TextStyle(fontSize: 12.0)),
            ),
          ),
        ),
      ],
    );
  }
}
