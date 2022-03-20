import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:timers/utils/app_preferences.dart';

import 'utils/theme.dart';

class AppDrawerMenu extends StatefulWidget {
  const AppDrawerMenu({Key? key}) : super(key: key);

  @override
  State<AppDrawerMenu> createState() => _AppDrawerMenuState();
}

class _AppDrawerMenuState extends State<AppDrawerMenu> {
  late Color _currentThemeColor;
  late bool _alwaysOn;
  late bool _autoStopAlarm;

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
    _currentThemeColor = AppPreferences.of(context).currentThemeColor;
    _alwaysOn = AppPreferences.of(context).alwaysOn;
    _autoStopAlarm = AppPreferences.of(context).autoStopAlarm;

    return Drawer(
        child: Column(
      children: [
        _buildDrawerHeader(context),
        GestureDetector(
          onTap: () async {
            await showDialog(
              context: context,
              builder: (BuildContext context) => const GetColorDialog(),
            );
            setState(() {
              _currentThemeColor = AppPreferences.of(context).currentThemeColor;
            });
          },
          child: ListTile(
            title: Text(
              'Set colour seed',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            leading: const Icon(Icons.color_lens),
            trailing: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: CircleAvatar(
                    radius: 15.0, backgroundColor: _currentThemeColor)),
          ),
        ),
        ListTile(
          title: Text(
            'Dark mode',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          leading: const Icon(Icons.brightness_6_outlined),
          // ignore: prefer_const_constructors
          trailing: ChangeThemeButtonWidget(),
        ),
        ListTile(
          title: Text(
            'Screen always on',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          leading: const Icon(Icons.phone_android),
          // ignore: prefer_const_constructors
          trailing: Switch.adaptive(
              value: _alwaysOn,
              onChanged: (value) {
                AppPreferences.of(context).setAlwaysOn(value);
                setState(() {
                  _alwaysOn = value;
                });
              }),
        ),
        ListTile(
          title: Text(
            'Auto Stop alarm',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          leading: const Icon(Icons.volume_up),
          // ignore: prefer_const_constructors
          trailing: Switch.adaptive(
              value: _autoStopAlarm,
              onChanged: (value) {
                AppPreferences.of(context).setAutoStopAlarm(value);
                setState(() {
                  _autoStopAlarm = value;
                });
              }),
        ),
        const Spacer(),
        ListTile(
          title: Center(
            child: Text(
              "IdeaSoft - version: ${_packageInfo.version.toString()}",
              style: (const TextStyle(fontSize: 12.0)),
            ),
          ),
        ),
      ],
    ));
  }

  SizedBox _buildDrawerHeader(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Padding(
        padding: const EdgeInsets.all(0),
        child: DrawerHeader(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Image.asset(
                    'assets/icon/icon.png',
                    fit: BoxFit.cover,
                    height: 60,
                  )),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  'Timers',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.apply(fontWeightDelta: 2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
