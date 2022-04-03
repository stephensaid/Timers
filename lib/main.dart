// // TODO: Choose alarm sound
// // TODO: Notifications if screen is off and alarm goes off
// // TODO: Dismiss alarm by waving
// // TODO: Clear elapsed timers by hand gesture

import 'dart:async';

import 'package:flutter/material.dart';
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

  // create new app preferences controller, which will get settings from shared preferences
  final appPreferences = AppPreferences(prefs);

  //TODO: Lock orientation option
  // SystemChrome.setPreferredOrientations(
  //     [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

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
  // final scaffoldKey = GlobalKey<ScaffoldState>();
  // ignore: unused_field
  late Timer _everySecond;

  AudioCache cache = AudioCache();
  AudioPlayer player = AudioPlayer();
  static const String _alarm = 'audio/alarm.mp3';
  static const String _warning = 'audio/warning.mp3';

  bool autoStopAlarm = true;

  List<MyTimer> timers = [];
  List<RunningTimer> runningTimers = [];
  List<RunningTimer> elapsedTimers = [];

  late BannerAd _banner1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final adState = Provider.of<AdState>(context);

    adState.initialization.then((status) {
      setState(() {
        _banner1 = BannerAd(
            size: AdSize.fullBanner,
            adUnitId: adState.bannerAdUnitId,
            listener: adState.adListener,
            request: const AdRequest())
          ..load();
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
      // key: scaffoldKey,
      appBar: AppBar(
        title: const Text("Timers"),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: IconButton(
              onPressed: () async {
                await getTimers();
                showModalBottomSheet<void>(
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  elevation: 10.0,
                  context: context,
                  builder: (BuildContext context) => makeDismissible(
                    child: DraggableScrollableSheet(
                      initialChildSize: 0.6,
                      minChildSize: 0.6,
                      maxChildSize: 0.9,
                      builder: (_, controller) => Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(15.0),
                            topRight: Radius.circular(15.0),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                  left: 12.0, right: 12.0, top: 8.0),
                              child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("Select timer",
                                        style: theme.textTheme.headline6),
                                    TextButton(
                                        onPressed: () {
                                          Navigator.of(context)
                                              .pop(); //close menu
                                          Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    CreateTimer(),
                                              ));
                                        },
                                        child: const Text("NEW PRESET"))
                                  ]),
                            ),
                            Expanded(
                              child: buildTimersList(controller),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.add_circle, size: 28),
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
            height: 60,
            child: Center(child: AdWidget(ad: _banner1)),
          ),
        ],
      ),
    );
  }

  buildTimersList(controller) {
    final theme = Theme.of(context);

    if (timers.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(left: 12.0, right: 12.0, top: 8.0),
        child: GridView.builder(
          controller: controller,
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
            getTimerTitle(timers[index].title),
            getTimeContainer(printDuration(timers[index].duration),
                timers[index].color, timers[index].foreColor),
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
          mainAxisExtent: 160,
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
    return Card(
      elevation: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          getTimerTitle(runningTimers[index].title),
          getTimeContainer(balanceToString(getTimerBalance(index)),
              runningTimers[index].color, runningTimers[index].foreColor),
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4.0, right: 4.0),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      runningTimers[index].duration +=
                          const Duration(minutes: 1);
                    });
                  },
                  child: Chip(
                    avatar: const CircleAvatar(
                      child: Icon(Icons.add_rounded),
                    ),
                    label: Text('1m',
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface)),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    runningTimers[index].duration += const Duration(minutes: 5);
                  });
                },
                child: Chip(
                  label: Text('5m',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface)),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.clear_rounded),
                onPressed: () {
                  setState(() {
                    runningTimers.removeAt(index);
                  });
                },
              ),
            ],
          )
        ],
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

      return SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 300.0,
          mainAxisExtent: 160,
          mainAxisSpacing: 10.0,
          crossAxisSpacing: 10.0,
          childAspectRatio: 3 / 2,
        ),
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
      child: Card(
        elevation: 3,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              getTimerTitle(elapsedTimers[index].title),
              getTimeContainer(printDuration(elapsedTimers[index].duration),
                  elapsedTimers[index].color, elapsedTimers[index].foreColor),
              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4.0),
                    child: Chip(
                      avatar: const CircleAvatar(
                        child: Icon(
                          Icons.timer_off_outlined,
                          size: 18,
                        ),
                      ),
                      label: Text(
                          "${simplyFormat(elapsedTimers[index].startTime.add(elapsedTimers[index].duration))}",
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface)),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      player.stop();
                      setState(() {
                        elapsedTimers.removeAt(index);
                      });
                    },
                  ),
                ],
              ),
            ]),
      ),
    );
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

  Widget getTimerTitle(title) {
    return Expanded(
      child: FittedBox(
        fit: BoxFit.contain,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          child: Text(
            title,
            style: Theme.of(context)
                .textTheme
                .headlineMedium!
                .apply(color: Theme.of(context).colorScheme.onSurface),
          ),
        ),
      ),
    );
  }

  Widget getTimeContainer(time, color, foreColor) {
    return Container(
      height: 65,
      width: MediaQuery.of(context).size.width,
      decoration: getContainerDecoration(color),
      child: Center(
          child: FittedBox(
        fit: BoxFit.cover,
        child: Text(
          time,
          style: (Theme.of(context)
              .textTheme
              .headlineLarge
              ?.apply(color: foreColor)),
        ),
      )),
    );
  }

  Widget makeDismissible({required Widget child}) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(),
        child: GestureDetector(onTap: () {}, child: child),
      );
}
