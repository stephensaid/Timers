import 'dart:async';

import 'package:date_format/date_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock/wakelock.dart';

import 'create_timer.dart';
import 'drawer_menu.dart';
import 'maintain_timers.dart';
import 'models/timers.dart';
import 'utils/app_preferences.dart';
import 'utils/theme.dart';
import 'utils/timer_card.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // https://stackoverflow.com/questions/53105320/how-to-load-theme-at-beginning-in-fluttter
  // load the shared preferences from disk before the app is started
  final prefs = await SharedPreferences.getInstance();

  // create new app preferences controller, which will get the currently selected from shared preferences
  final appPreferences = AppPreferences(prefs);

  runApp(MyApp(appPreferences: appPreferences));
}

class MyApp extends StatelessWidget {
  final AppPreferences appPreferences;

  const MyApp({Key? key, required this.appPreferences}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // // set initial always on setting

    bool _alwaysOn = appPreferences.alwaysOn;
    Wakelock.toggle(enable: _alwaysOn);

    // use AnimatedBuilder to listen to theme changes (listen to ChangeNotifier)
    // the app will be rebuilt when the theme changes
    return AnimatedBuilder(
      animation: appPreferences,
      builder: (context, _) {
        // wrap app in inherited widget to provide the AppPreferences to all pages
        return AppPreferencesProvider(
          controller: appPreferences,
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
    Color themeColor = appPreferences.currentThemeColor;

    switch (appPreferences.currentTheme) {
      case "dark":
        return myThemes(context, "darkTheme", themeColor);
      case "light":
      default:
        return myThemes(context, "lightTheme", themeColor);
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
  final scaffoldKey = GlobalKey<ScaffoldState>();
  List<MyTimer> timers = [];
  List<RunningTimer> runningTimers = [];
  List<RunningTimer> elapsedTimers = [];
  // ignore: unused_field
  late Timer _everySecond;

  @override
  void initState() {
    super.initState();
    getTimers();
    // TODO: Only run timer when we have running timers
    // defines a timer
    _everySecond = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      setState(() {});
    });
  }

  getTimers() async {
    await widget.storage.readTimerJson().then((dynamic contents) {
      setState(() {
        timers = contents;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
        key: scaffoldKey,
        appBar: AppBar(title: const Text("Timers")),
        drawer: const Drawer(child: AppDrawerMenu()),
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            await getTimers();
            showModalBottomSheet<void>(
              context: context,
              builder: (BuildContext context) {
                return SizedBox(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                          child: buildTimersList(),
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
        body: CustomScrollView(
          slivers: [
            buildElapsedTimersList(),
            buildRunningTimersList(),
          ],
        ));
  }

  buildTimersList() {
    final theme = Theme.of(context);

    if (timers.isNotEmpty) {
      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        itemCount: timers.length,
        itemBuilder: (BuildContext context, int index) {
          return buildTimerCard(timers, index);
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
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Text("Create a timer",
                  style: theme.textTheme.headlineSmall?.apply(
                      color: theme.colorScheme.onSurface.withOpacity(0.7))),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); //close menu
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CreateTimer(),
                    ));
                Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MaintainTimers(),
                    ));
              },
              child: const Text("Maintain timers"),
            )
          ]),
        ),
      );
    }
  }

  buildTimerCard(timers, index) {
    return GestureDetector(
      onTap: () {
        RunningTimer rt = RunningTimer(
            timers[index].title,
            timers[index].duration,
            timers[index].image,
            timers[index].color,
            DateTime.now(),
            timers[index].foreColor);

        setState(() {
          runningTimers.add(rt);

          runningTimers.sort((a, b) => a.startTime
              .add(a.duration)
              .difference(DateTime.now())
              .inSeconds
              .toInt()
              .compareTo(b.startTime
                  .add(b.duration)
                  .difference(DateTime.now())
                  .inSeconds
                  .toInt()));
        });

        Navigator.pop(context);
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
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: timers[index].foreColor),
                      ),
                    ),
                    Text(
                      "Time: " + printDuration(timers[index].duration),
                      style: TextStyle(color: timers[index].foreColor),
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

  buildRunningTimersList() {
    final theme = Theme.of(context);
    if (runningTimers.isNotEmpty) {
      return SliverList(
        delegate: SliverChildBuilderDelegate(
          (BuildContext context, int index) {
            return buildRunningTimerCards(runningTimers, index);
          },
          childCount: runningTimers.length,
        ),
      );
    } else {
      return SliverFillRemaining(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 150.0),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 80,
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Text("Start a timer",
                        style: theme.textTheme.headlineSmall?.apply(
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.7))),
                  ),
                ]),
          ),
        ),
      );
    }
  }

  buildRunningTimerCards(List<RunningTimer> runningTimers, int index) {
    return GestureDetector(
      onDoubleTap: () {
        if (runningTimers[index]
            .startTime
            .add(runningTimers[index].duration)
            .isBefore(DateTime.now())) {
          runningTimers.removeAt(index);
        } else {
          showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  elevation: 24.0,
                  title: const Text("Delete timer"),
                  content: Container(
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: runningTimers[index].color,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8.0, horizontal: 24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.only(bottom: 8.0, top: 8.0),
                            child: textTitle(index),
                          ),
                          Text(
                            "Time: " +
                                printDuration(runningTimers[index].duration),
                            style: TextStyle(
                                color: runningTimers[index].foreColor),
                          )
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                      child: const Text('CANCEL'),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    TextButton(
                      child: const Text('DELETE',
                          style: TextStyle(color: Colors.red)),
                      onPressed: () {
                        runningTimers.removeAt(index);
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                );
              });
        }
      },
      onTap: () {
        if (runningTimers[index]
            .startTime
            .add(runningTimers[index].duration)
            .isBefore(DateTime.now())) {
          setState(() {
            runningTimers.removeAt(index);
          });
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3.0),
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
                      style: TextStyle(color: runningTimers[index].foreColor),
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
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(color: runningTimers[index].foreColor),
      );
    } else {
      return Text(
        runningTimers[index].title,
        style: Theme.of(context)
            .textTheme
            .headlineSmall
            ?.copyWith(color: runningTimers[index].foreColor),
      );
    }
  }

  getTimeBalance(int index) {
    final theme = Theme.of(context);
    String twoDigits(int n) => n.toString().padLeft(2, "0");

    DateTime endTime =
        runningTimers[index].startTime.add(runningTimers[index].duration);
    Duration balance = endTime.difference(DateTime.now());

    if (balance.inSeconds <= 0) {
      elapsedTimers.add(runningTimers[index]);
      runningTimers.removeAt(index);
      soundAlarm(elapsedTimers.length - 1);
    } else if (balance.inMinutes < 1) {
      // SECONDS
      return RichText(
        text: TextSpan(
            text: balance.inSeconds.toString(),
            style: theme.textTheme.displayMedium
                ?.apply(color: runningTimers[index].foreColor),
            children: [
              TextSpan(
                  text: "s",
                  style: theme.textTheme.titleLarge
                      ?.apply(color: runningTimers[index].foreColor))
            ]),
      );
    } else if (balance.inHours < 1) {
      // MINUTES SECONDS
      return RichText(
        text: TextSpan(
            text: balance.inMinutes.toString(),
            style: theme.textTheme.displaySmall
                ?.apply(color: runningTimers[index].foreColor),
            children: [
              TextSpan(
                  text: "m ",
                  style: theme.textTheme.bodyLarge
                      ?.apply(color: runningTimers[index].foreColor)),
              TextSpan(
                  text: (balance.inSeconds.remainder(60)).toString(),
                  style: theme.textTheme.headlineSmall
                      ?.apply(color: runningTimers[index].foreColor)),
            ]),
      );
    } else {
      // HOURS MINUTES SECONDS
      return RichText(
        text: TextSpan(
            text: balance.inHours.toString(),
            style: theme.textTheme.headlineSmall
                ?.apply(color: runningTimers[index].foreColor),
            children: [
              TextSpan(
                  text: ":",
                  style: theme.textTheme.bodyLarge
                      ?.apply(color: runningTimers[index].foreColor)),
              TextSpan(
                  text: (twoDigits(balance.inMinutes.remainder(60))).toString(),
                  style: theme.textTheme.headlineSmall
                      ?.apply(color: runningTimers[index].foreColor)),
              TextSpan(
                  text: "m ",
                  style: theme.textTheme.bodyLarge
                      ?.apply(color: runningTimers[index].foreColor)),
              TextSpan(
                  text: (balance.inSeconds.remainder(60)).toString(),
                  style: theme.textTheme.headlineSmall
                      ?.apply(color: runningTimers[index].foreColor)),
            ]),
      );
    }
  }

  soundAlarm(int index) {
    FlutterRingtonePlayer.play(
      android: AndroidSounds.notification,
      ios: IosSounds.glass,
      looping: false, // Android only - API >= 28
      volume: 1.0, // Android only - API >= 28
      asAlarm: true, // Android only - all APIs
    );
  }

  buildElapsedTimersList() {
    if (elapsedTimers.isNotEmpty) {
      elapsedTimers.sort((a, b) => b.startTime
          .add(b.duration)
          .difference(DateTime.now())
          .inSeconds
          .toInt()
          .compareTo(a.startTime
              .add(a.duration)
              .difference(DateTime.now())
              .inSeconds
              .toInt()));

      return SliverList(
        delegate: SliverChildBuilderDelegate(
          (BuildContext context, int index) {
            return buildElapsedTimerCards(elapsedTimers, index);
          },
          childCount: elapsedTimers.length,
        ),
      );
    } else {
      return SliverToBoxAdapter(
        child: Container(),
      );
    }
  }

  buildElapsedTimerCards(List<RunningTimer> elapsedTimers, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Card(
        elevation: 6.0,
        color: elapsedTimers[index].color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: elapsedTimers[index].color,
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 0, right: 18.0),
                child: getMyIcon(elapsedTimers[index]),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0, top: 8.0),
                    child: Text(
                      elapsedTimers[index].title,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(color: elapsedTimers[index].foreColor),
                    ),
                  ),
                  Text(
                    "Time: " + printDuration(elapsedTimers[index].duration),
                    style: TextStyle(color: elapsedTimers[index].foreColor),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                        "Ended: ${formatDate(elapsedTimers[index].startTime.add(elapsedTimers[index].duration), [
                              HH,
                              ':',
                              nn
                            ])}",
                        style:
                            TextStyle(color: elapsedTimers[index].foreColor)),
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: 120,
                height: 100,
                child: Center(
                  child: Icon(
                    Icons.alarm_on_outlined,
                    size: 60,
                    color: elapsedTimers[index].foreColor,
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  // showElapsedTimersCard() {
  //   if (elapsedTimers.isEmpty) return Container();

  //   return SingleChildScrollView(
  //     child: ExpansionTile(
  //       title: const Text("Elapsed timers"),
  //       children: [buildElapsedTimersList()],
  //     ),
  //   );

  // }
}


  // Padding(
    //   padding: const EdgeInsets.all(8.0),
    //   child: Card(
    //     color: theme.colorScheme.surface,
    //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    //     elevation: 10,
    //     key: UniqueKey(),
    //     child: SizedBox(
    //       width: MediaQuery.of(context).size.width,
    //       height: 100,
    //       child: Column(children: [
    //         Padding(
    //           padding: const EdgeInsets.all(8.0),
    //           child: Text("Show elpased timers",
    //               style: theme.textTheme.titleMedium),
    //         ),
    //         const Divider(),
    //         SizedBox(
    //           height: 40,
    //           child: Row(
    //             children: [
    //               Expanded(
    //                 child: TextButton(
    //                   onPressed: () {
    //                     scaffoldKey.currentState!.showBottomSheet(
    //                       (context) {
    //                         return Container(
    //                             color: theme.colorScheme.surfaceVariant,
    //                             height: 450,
    //                             child: buildElapsedTimersList());
    //                       },
    //                     );
    //                   },
    //                   child: const Text("SHOW"),
    //                 ),
    //               ),
    //               const VerticalDivider(
    //                 thickness: 1.0,
    //               ),
    //               Expanded(
    //                 child: TextButton(
    //                   onPressed: () {
    //                     Navigator.of(context).pop();
    //                     elapsedTimers.clear();
    //                   },
    //                   child: const Text("CLEAR"),
    //                 ),
    //               ),
    //             ],
    //           ),
    //         )
    //       ]),
    //     ),
    //   ),
    // );