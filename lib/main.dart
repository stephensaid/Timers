import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timers/ad_state.dart';
import 'package:wakelock/wakelock.dart';
import 'package:audioplayers/audioplayers.dart';

import 'create_timer.dart';
import 'drawer_menu.dart';
import 'intro_screens.dart';
import 'models/timers.dart';
import 'utils/app_preferences.dart';
import 'utils/extensions.dart';
import 'utils/theme.dart';
import 'utils/timer_card.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // https://stackoverflow.com/questions/53105320/how-to-load-theme-at-beginning-in-fluttter
  // load the shared preferences from disk before the app is started
  final initFuture = MobileAds.instance.initialize();
  final adState = AdState(initFuture);

  final prefs = await SharedPreferences.getInstance();

  // create new app preferences controller, which will get the currently selected from shared preferences
  final appPreferences = AppPreferences(prefs);
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

  runApp(
    Provider.value(
      value: adState,
      builder: (context, child) => MyApp(appPreferences: appPreferences),
    ),
  );
}

class MyApp extends StatelessWidget {
  final AppPreferences appPreferences;

  const MyApp({Key? key, required this.appPreferences}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool _alwaysOn = appPreferences.alwaysOn;
    Wakelock.toggle(enable: _alwaysOn);
    bool showIntro = appPreferences.showIntro;

    //TODO: to remove this line
    // appPreferences.setShowIntro(true);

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
            home: (showIntro) ? MyIntroScreens() : MyHomePage(),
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
  late BannerAd _banner1;
  // late BannerAd _banner2;

  AudioCache cache = AudioCache();
  AudioPlayer player = AudioPlayer();
  static const String _alarm = 'alarm.mp3';
  static const String _warning = 'warning.mp3';

  bool autoStopAlarm = true;

  List<MyTimer> timers = [];
  List<RunningTimer> runningTimers = [];
  List<RunningTimer> elapsedTimers = [];
  // ignore: unused_field
  late Timer _everySecond;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final adState = Provider.of<AdState>(context);

    adState.initialization.then((status) {
      setState(() {
        _banner1 = BannerAd(
            size: AdSize.banner,
            adUnitId: adState.bannerAdUnitId,
            listener: adState.adListener,
            request: const AdRequest())
          ..load();

        // _banner2 = BannerAd(
        //     size: AdSize.banner,
        //     adUnitId: adState.bannerAdUnitId,
        //     listener: adState.adListener,
        //     request: const AdRequest())
        //   ..load();
      });
    });
  }

  @override
  void initState() {
    super.initState();

    getTimers();

    _everySecond = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      setState(() {
        pruneRunningTimers();
      });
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
      appBar: AppBar(
        title: const Text("Timers"),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: IconButton(
              onPressed: () async {
                await getTimers();
                showModalBottomSheet<void>(
                  elevation: 10.0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.0)),
                  context: context,
                  builder: (BuildContext context) {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                              left: 12.0, right: 12.0, top: 8.0),
                          child: Row(children: [
                            Expanded(
                              child: Text("Select timer",
                                  style: theme.textTheme.headline6),
                            ),
                            TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop(); //close menu
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => CreateTimer(),
                                      ));
                                },
                                child: const Text("NEW PRESET"))
                          ]),
                        ),
                        Expanded(
                          child: buildTimersList(),
                        ),
                      ],
                    );
                  },
                );
              },
              icon: const Icon(Icons.add_circle_outline),
            ),
          )
        ],
      ),
      drawer: const Drawer(child: AppDrawerMenu()),
      body: Column(
        children: [
          Expanded(
            child: CustomScrollView(
              shrinkWrap: true,
              slivers: [
                buildElapsedTimersList(),
                buildRunningTimersList(),
              ],
            ),
          ),
          SizedBox(
            height: 50,
            child: AdWidget(ad: _banner1),
          ),
        ],
      ),
    );
  }

  buildTimersList() {
    final theme = Theme.of(context);

    if (timers.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(left: 12.0, right: 12.0, top: 8.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 300,
              mainAxisExtent: 130,
              childAspectRatio: 3 / 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10),
          itemCount: timers.length,
          itemBuilder: (BuildContext context, int index) {
            return buildTimerCard(timers, index);
          },
        ),
      );
    } else {
      return Center(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.timer_outlined,
                size: 60,
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text("Create a timer",
                    style: theme.textTheme.titleLarge?.apply(
                        color: theme.colorScheme.onSurface.withOpacity(0.7))),
              ),
              TextButton(
                child: const Text("NEW PRESET"),
                onPressed: () {
                  Navigator.of(context).pop(); //close menu
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CreateTimer(),
                      ));
                },
              )
            ]),
      );
    }
  }

  buildTimerCard(timers, index) {
    return GestureDetector(
      onLongPress: () async {
        Navigator.of(context).pop(); //close menu
        await Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => CreateTimer(timerIndex: index)));
        await getTimers();
      },
      onTap: () {
        RunningTimer rt = RunningTimer(
            timers[index].title,
            timers[index].duration,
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
      child: Card(
        elevation: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.contain,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12.0, vertical: 8.0),
                  child: Text(
                    timers[index].title,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium!
                        .apply(color: Theme.of(context).colorScheme.onSurface),
                  ),
                ),
              ),
            ),
            Container(
              height: 65,
              width: MediaQuery.of(context).size.width,
              decoration: getContainerDecoration(timers[index].color),
              child: Center(
                  child: FittedBox(
                fit: BoxFit.cover,
                child: Text(
                  printDuration(timers[index].duration),
                  style: (Theme.of(context)
                      .textTheme
                      .headlineLarge
                      ?.apply(color: timers[index].foreColor)),
                ),
              )),
            )
          ],
        ),
      ),
    );
  }

  pruneRunningTimers() {
    if (runningTimers.isEmpty) return;

    int index = 0;

    do {
      Duration balance = getTimerBalance(index);

      if (balance.inSeconds >= 1) break;

      if (balance.inSeconds <= 0) {
        elapsedTimers.add(runningTimers[index]);
        runningTimers.removeAt(index);
        soundAlarm();
        index++;
      }
    } while (index <= runningTimers.length);
  }

  buildRunningTimersList() {
    final theme = Theme.of(context);

    if (runningTimers.isNotEmpty) {
      return SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 300.0,
          mainAxisExtent: 130,
          mainAxisSpacing: 10.0,
          crossAxisSpacing: 10.0,
          childAspectRatio: 3 / 2,
        ),
        delegate: SliverChildBuilderDelegate(
          (BuildContext context, int index) {
            return buildRunningTimerCards(runningTimers, index);
          },
          childCount: runningTimers.length,
        ),
      );
    } else if (elapsedTimers.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 150.0),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 60,
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text("Start a timer",
                        style: theme.textTheme.headlineSmall?.apply(
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.7))),
                  ),
                ]),
          ),
        ),
      );
    } else {
      return SliverToBoxAdapter(child: Container());
    }
  }

  buildRunningTimerCards(List<RunningTimer> runningTimers, int index) {
    return GestureDetector(
      onDoubleTap: () {
        showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                contentPadding: EdgeInsets.zero,
                elevation: 24.0,
                title: const Text("Delete timer"),
                content: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18.0),
                  child: Container(
                    height: 100,
                    decoration:
                        getContainerDecoration(runningTimers[index].color),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.contain,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                  bottom: 8.0, top: 8.0, right: 8.0),
                              child: Text(runningTimers[index].title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium!
                                      .apply(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface)),
                            ),
                          ),
                          Text(
                              "Time: " +
                                  printDuration(runningTimers[index].duration),
                              style: TextStyle(
                                  color:
                                      Theme.of(context).colorScheme.onSurface))
                        ],
                      ),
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
                      setState(() {
                        runningTimers.removeAt(index);
                      });
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              );
            });
      },
      child: Card(
        elevation: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.contain,
                child: Padding(
                  padding:
                      const EdgeInsets.only(bottom: 8.0, top: 8.0, right: 12.0),
                  child: Text(
                    runningTimers[index].title,
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium!
                        .apply(color: Theme.of(context).colorScheme.onSurface),
                  ),
                ),
              ),
            ),
            Container(
              height: 65,
              width: MediaQuery.of(context).size.width,
              decoration: getContainerDecoration(timers[index].color),
              child: Center(
                  child: FittedBox(
                fit: BoxFit.cover,
                child: Text(
                  balanceToString(getTimerBalance(index)),
                  style: (Theme.of(context)
                      .textTheme
                      .headlineLarge
                      ?.apply(color: timers[index].foreColor)),
                ),
              )),
            )
          ],
        ),
      ),
    );
  }

  getTimeBalance(int index) {
    final theme = Theme.of(context);
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    Duration balance = getTimerBalance(index);

    if (balance.inMinutes < 1) {
      // SECONDS
      return RichText(
        text: TextSpan(
            text: balance.inSeconds.toString(),
            style: theme.textTheme.displaySmall
                ?.apply(color: Theme.of(context).colorScheme.onSurface),
            children: [
              TextSpan(
                  text: "s",
                  style: theme.textTheme.headlineSmall
                      ?.apply(color: Theme.of(context).colorScheme.onSurface))
            ]),
      );
    } else if (balance.inHours < 1) {
      // MINUTES SECONDS
      return RichText(
        text: TextSpan(
            text: balance.inMinutes.toString(),
            style: theme.textTheme.displaySmall
                ?.apply(color: Theme.of(context).colorScheme.onSurface),
            children: [
              TextSpan(
                text: "m ",
                style: theme.textTheme.bodyLarge
                    ?.apply(color: Theme.of(context).colorScheme.onSurface),
              ),
              TextSpan(
                  text: (balance.inSeconds.remainder(60)).toString(),
                  style: theme.textTheme.headlineSmall
                      ?.apply(color: Theme.of(context).colorScheme.onSurface)),
            ]),
      );
    } else {
      // HOURS MINUTES SECONDS
      return RichText(
        text: TextSpan(
            text: balance.inHours.toString(),
            style: theme.textTheme.headlineSmall
                ?.apply(color: Theme.of(context).colorScheme.onSurface),
            children: [
              TextSpan(
                  text: ":",
                  style: theme.textTheme.bodyLarge
                      ?.apply(color: Theme.of(context).colorScheme.onSurface)),
              TextSpan(
                  text: (twoDigits(balance.inMinutes.remainder(60))).toString(),
                  style: theme.textTheme.headlineSmall
                      ?.apply(color: Theme.of(context).colorScheme.onSurface)),
              TextSpan(
                  text: "m ",
                  style: theme.textTheme.bodyLarge
                      ?.apply(color: Theme.of(context).colorScheme.onSurface)),
              TextSpan(
                  text: (balance.inSeconds.remainder(60)).toString(),
                  style: theme.textTheme.headlineSmall
                      ?.apply(color: Theme.of(context).colorScheme.onSurface)),
            ]),
      );
    }
  }

  soundAlarm() async {
    autoStopAlarm = AppPreferences.of(context).autoStopAlarm;

    if (!autoStopAlarm) cache.play(_warning);

    if (player.state == PlayerState.PLAYING) {
      return;
    }

    if (autoStopAlarm) {
      player = await cache.play(_alarm);
    } else {
      player = await cache.loop(_alarm);
    }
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
    return GestureDetector(
      onTap: () {
        player.stop();
        setState(() {
          elapsedTimers.removeAt(index);
        });
      },
      child: Container(
        height: 100,
        decoration: getContainerDecoration(elapsedTimers[index].color),
        child: Row(
          children: [
            Expanded(
                child: Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.contain,
                      child: Padding(
                        padding: const EdgeInsets.only(
                            bottom: 6.0, top: 6.0, right: 12.0),
                        child: Text(
                          elapsedTimers[index].title,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .apply(
                                  color:
                                      Theme.of(context).colorScheme.onSurface),
                        ),
                      ),
                    ),
                    Text(
                      "Time: " + printDuration(elapsedTimers[index].duration),
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface),
                    ),
                    Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                            "Ended: ${simplyFormat(elapsedTimers[index].startTime.add(elapsedTimers[index].duration))}",
                            style: TextStyle(
                                color:
                                    Theme.of(context).colorScheme.onSurface)))
                  ]),
            )),
            Padding(
              padding: const EdgeInsets.only(right: 18.0),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.alarm_on_outlined,
                        size: 50,
                        color: Theme.of(context).colorScheme.onSurface),
                  ]),
            )
          ],
        ),
      ),
    );
  }

  getClearElapsedTimersButton() {
    if (elapsedTimers.isNotEmpty) {
      return FloatingActionButton.small(
        key: UniqueKey(),
        elevation: 8.0,
        onPressed: () {
          showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  elevation: 24.0,
                  title: const Text("Clear elapsed timers"),
                  content: const Text("Clear all elapsed timers"),
                  actions: [
                    TextButton(
                      child: const Text('CANCEL'),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    TextButton(
                      child: const Text('CLEAR',
                          style: TextStyle(color: Colors.red)),
                      onPressed: () {
                        player.stop();
                        setState(() {
                          elapsedTimers.clear();
                        });
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                );
              });
        },
        child: const Icon(Icons.clear_all),
      );
    } else {
      return Container();
    }
  }

  Duration getTimerBalance(index) {
    DateTime endTime =
        runningTimers[index].startTime.add(runningTimers[index].duration);
    Duration balance = endTime.difference(DateTime.now());

    return balance;
  }

  String balanceToString(balance) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");

    return "${balance.inHours}:${twoDigits(balance.inMinutes.remainder(60))}:${twoDigits(balance.inSeconds.remainder(60))}";
  }
}
