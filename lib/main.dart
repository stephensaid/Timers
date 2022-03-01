import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'drawer_menu.dart';
import 'models/timers.dart';
import 'utils/theme.dart';
import 'utils/timer_card.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // https://stackoverflow.com/questions/53105320/how-to-load-theme-at-beginning-in-fluttter
  // load the shared preferences from disk before the app is started
  final prefs = await SharedPreferences.getInstance();

  // create new theme controller, which will get the currently selected from shared preferences
  final themeController = ThemeController(prefs);

  runApp(MyApp(themeController: themeController));
}

class MyApp extends StatelessWidget {
  final ThemeController themeController;

  const MyApp({Key? key, required this.themeController}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // use AnimatedBuilder to listen to theme changes (listen to ChangeNotifier)
    // the app will be rebuilt when the theme changes
    return AnimatedBuilder(
      animation: themeController,
      builder: (context, _) {
        // wrap app in inherited widget to provide the ThemeController to all pages
        return ThemeControllerProvider(
          controller: themeController,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Timers',
            theme: buildMyTheme(context),
            home: MyHomePage(),
          ),
        );
      },
    );
  }

  buildMyTheme(BuildContext context) {
    switch (themeController.currentTheme) {
      case "dark":
        return myThemes(context, "darkTheme");
      case "light":
      default:
        return myThemes(context, "lightTheme");
    }
  }
}

class MyHomePage extends StatefulWidget {
  MyHomePage({Key? key}) : super(key: key);
  final TimerStorage storage = TimerStorage();

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<MyTimer> timers = [];
  List<RunningTimer> runningTimers = [];
  // ignore: unused_field
  late Timer _everySecond;

  @override
  void initState() {
    super.initState();
    getTimers();
    print("check initState");
    // defines a timer
    _everySecond = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      setState(() {});
    });
  }

  getTimers() {
    widget.storage.readTimerJson().then((dynamic contents) {
      setState(() {
        timers = contents;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text("Timers")),
      drawer: const Drawer(child: AppDrawerMenu()),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await getTimers();
          showModalBottomSheet<void>(
            context: context,
            builder: (BuildContext context) {
              return SizedBox(
                // height: MediaQuery.of(context).size.height ,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    // mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12.0,
                          horizontal: 12,
                        ),
                        child: Text("Select timer",
                            style: theme.textTheme.headline6),
                      ),
                      Expanded(
                        child: buildList(),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        child: const Icon(Icons.add),
      ),
      body: buildRunningTimers(),
    );
  }

  buildList() {
    final theme = Theme.of(context);

    if (timers.isNotEmpty) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        itemCount: timers.length,
        itemBuilder: (BuildContext context, int index) {
          return buildCard(timers, index);
        },
      );
    } else {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 150.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Icon(
              Icons.timer_outlined,
              size: 80,
              color: theme.colorScheme.onSurface.withOpacity(0.2),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Text("Start a timer",
                  style: theme.textTheme.headlineSmall?.apply(
                      color: theme.colorScheme.onBackground.withOpacity(0.3))),
            ),
          ]),
        ),
      );
    }
  }

  buildCard(timers, index) {
    return GestureDetector(
      onTap: () {
        setState(() {
          RunningTimer rt = RunningTimer(
              timers[index].title,
              timers[index].duration,
              timers[index].image,
              timers[index].color,
              DateTime.now());
          runningTimers.add(rt);
          Navigator.pop(context);
        });
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 3.0,
        ),
        child: Card(
          elevation: 6.0,
          color: timers[index].color,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: timers[index].color,
            ),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 0, right: 18.0),
                  child: getMyIcon(timers[index]),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0, top: 8.0),
                      child: Text(
                        timers[index].title,
                        style: Theme.of(context).textTheme.headline4?.copyWith(
                            color: useWhiteForeground(timers[index].color)
                                ? Colors.white
                                : Colors.black),
                      ),
                    ),
                    Text(
                      "Time: " + printDuration(timers[index].duration),
                      style: TextStyle(
                          color: useWhiteForeground(timers[index].color)
                              ? Colors.white
                              : Colors.black),
                    )
                  ],
                ),
                // Text("3")
              ],
            ),
          ),
        ),
      ),
    );
  }

  buildRunningTimers() {
    final theme = Theme.of(context);

    if (runningTimers.isNotEmpty) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        itemCount: runningTimers.length,
        itemBuilder: (BuildContext context, int index) {
          return buildRunningCards(runningTimers, index);
        },
      );
    } else {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 150.0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Icon(
              Icons.timer_outlined,
              size: 80,
              color: theme.colorScheme.onSurface.withOpacity(0.2),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Text("Create a timer",
                  style: theme.textTheme.headlineSmall?.apply(
                      color: theme.colorScheme.onBackground.withOpacity(0.3))),
            ),
            //TODO: Create an EleveatedButton to Maintain Timers
          ]),
        ),
      );
    }
  }

  buildRunningCards(List<RunningTimer> runningTimers, int index) {
    return Dismissible(
      key: UniqueKey(),
      onDismissed: (direction) async {
        await removeTimer(index);
      },
      background: Container(
        alignment: Alignment.centerLeft,
        color: Colors.red,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 30.0),
          child: Icon(
            Icons.cancel,
            size: 30,
            color: Colors.white,
          ),
        ),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        color: Colors.red,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0),
          child: Icon(
            Icons.cancel,
            size: 30,
            color: Colors.white,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 3.0,
        ),
        child: Card(
          elevation: 6.0,
          color: runningTimers[index].color,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Container(
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: runningTimers[index].color,
            ),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 0, right: 18.0),
                  child: getMyIcon(runningTimers[index]),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0, top: 8.0),
                      child: textTitle(index),
                    ),
                    Text(
                      "Time: " + printDuration(runningTimers[index].duration),
                      style: TextStyle(
                          color: useWhiteForeground(runningTimers[index].color)
                              ? Colors.white
                              : Colors.black),
                    )
                  ],
                ),
                const Spacer(),
                SizedBox(
                  width: 120,
                  height: 100,
                  child: Center(
                    child: getTimeBalance(index),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  textTitle(int index) {
    // TODO: Wrap text depending on size
    if (runningTimers[index].title.length > 8) {
      return Text(
        runningTimers[index].title,
        style: Theme.of(context).textTheme.headline5?.copyWith(
            color: useWhiteForeground(runningTimers[index].color)
                ? Colors.white
                : Colors.black),
      );
    } else {
      return Text(
        runningTimers[index].title,
        style: Theme.of(context).textTheme.headline4?.copyWith(
            color: useWhiteForeground(runningTimers[index].color)
                ? Colors.white
                : Colors.black),
      );
    }
  }

// TODO: Sort running timers
// TODO: Sound alarm when time is up
  getTimeBalance(int index) {
    final theme = Theme.of(context);
    String twoDigits(int n) => n.toString().padLeft(2, "0");

    DateTime endTime =
        runningTimers[index].startTime.add(runningTimers[index].duration);
    Duration balance = endTime.difference(DateTime.now());

    if (balance.inSeconds <= 0) {
      return const Icon(
        Icons.alarm_on_outlined,
        size: 60,
      );
    } else if (balance.inMinutes < 1) {
      // SECONDS
      return RichText(
        text: TextSpan(
            text: balance.inSeconds.toString(),
            style: theme.textTheme.displayMedium?.apply(
                color: useWhiteForeground(timers[index].color)
                    ? Colors.white
                    : Colors.black),
            children: [
              TextSpan(
                  text: "s",
                  style: theme.textTheme.headline6?.apply(
                      color: useWhiteForeground(timers[index].color)
                          ? Colors.white
                          : Colors.black))
            ]),
      );
    } else if (balance.inHours < 1) {
      // MINUTES SECONDS
      return RichText(
        text: TextSpan(
            text: balance.inMinutes.toString(),
            style: theme.textTheme.displaySmall?.apply(
                color: useWhiteForeground(timers[index].color)
                    ? Colors.white
                    : Colors.black),
            children: [
              TextSpan(
                  text: "m ",
                  style: theme.textTheme.bodyLarge?.apply(
                      color: useWhiteForeground(timers[index].color)
                          ? Colors.white
                          : Colors.black)),
              TextSpan(
                  text: (balance.inSeconds.remainder(60)).toString(),
                  style: theme.textTheme.headlineSmall?.apply(
                      color: useWhiteForeground(timers[index].color)
                          ? Colors.white
                          : Colors.black)),
            ]),
      );
    } else {
      // HOURS MINUTES SECONDS
      return RichText(
        text: TextSpan(
            text: balance.inHours.toString(),
            style: theme.textTheme.headlineSmall?.apply(
                color: useWhiteForeground(timers[index].color)
                    ? Colors.white
                    : Colors.black),
            children: [
              TextSpan(
                  text: ":",
                  style: theme.textTheme.bodyLarge?.apply(
                      color: useWhiteForeground(timers[index].color)
                          ? Colors.white
                          : Colors.black)),
              TextSpan(
                  text: (twoDigits(balance.inMinutes.remainder(60))).toString(),
                  style: theme.textTheme.headlineSmall?.apply(
                      color: useWhiteForeground(timers[index].color)
                          ? Colors.white
                          : Colors.black)),
              TextSpan(
                  text: "m ",
                  style: theme.textTheme.bodyLarge?.apply(
                      color: useWhiteForeground(timers[index].color)
                          ? Colors.white
                          : Colors.black)),
              TextSpan(
                  text: (balance.inSeconds.remainder(60)).toString(),
                  style: theme.textTheme.headlineSmall?.apply(
                      color: useWhiteForeground(timers[index].color)
                          ? Colors.white
                          : Colors.black)),
            ]),
      );
    }
  }

  removeTimer(index) async {
    runningTimers.removeAt(index);
  }
}
