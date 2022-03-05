import 'package:flutter/material.dart';

import 'maintain_timers.dart';
import 'utils/theme.dart';
import 'settings.dart';

class AppDrawerMenu extends StatefulWidget {
  const AppDrawerMenu({Key? key}) : super(key: key);

  @override
  State<AppDrawerMenu> createState() => _AppDrawerMenuState();
}

class _AppDrawerMenuState extends State<AppDrawerMenu> {
  @override
  Widget build(BuildContext context) {
    return Drawer(
        child: ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildDrawerHeader(context),
        ListTile(
          title: Text(
            'Maintain timers',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          leading: const Icon(Icons.timer_outlined),
          onTap: () {
            Navigator.of(context).pop();
            Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MaintainTimers(),
                ));
          },
        ),
        ListTile(
          title: Text(
            'Settings',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          leading: const Icon(Icons.settings_outlined),
          onTap: () {
            Navigator.of(context).pop();
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => const SettingsPage()));
          },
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
      ],
    ));
  }

  SizedBox _buildDrawerHeader(BuildContext context) {
    return SizedBox(
      height: 100,
      child: Padding(
        padding: const EdgeInsets.all(0),
        child: DrawerHeader(
          child: Row(children: [
            const Padding(
              padding: EdgeInsets.only(right: 8.0, left: 1.0),
              child: Icon(Icons.timer_outlined),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: Text(
                'Timers',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.apply(fontWeightDelta: 3),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
