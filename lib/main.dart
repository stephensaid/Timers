import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'alarm.dart';
import 'expired.dart';
import 'home.dart';
import 'store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final alarm = AndroidAlarm();
  await alarm.init();
  final store = Store(await SharedPreferences.getInstance(), alarm, await getApplicationDocumentsDirectory());
  void keepAwake() => WakelockPlus.toggle(enable: store.keepAwake);
  keepAwake();
  store.addListener(keepAwake);
  runApp(TimersApp(store));
}

class TimersApp extends StatefulWidget {
  const TimersApp(this.store, {super.key});

  final Store store;

  @override
  State<TimersApp> createState() => _TimersAppState();
}

class _TimersAppState extends State<TimersApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onShow: widget.store.resume,
      onResume: widget.store.resume,
      onHide: widget.store.pause,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.store,
    builder: (context, _) => MaterialApp(
      title: 'Timers',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(widget.store.themeColor, widget.store.dark),
      // On top of every screen and sheet, wherever the user is in the app.
      builder: (context, child) => Stack(children: [child!, ExpiredSheet(widget.store)]),
      home: HomePage(widget.store),
    ),
  );
}

ThemeData buildTheme(Color color, bool dark) {
  Color lighter(double by) => Color.lerp(color, Colors.white, by)!;
  Color darker(double by) => Color.lerp(color, Colors.black, by)!;
  final primary = dark ? lighter(0.5) : color;
  final card = dark ? const Color(0xFF1F242D) : Colors.white;
  final scheme = ColorScheme.fromSeed(seedColor: color, brightness: dark ? Brightness.dark : Brightness.light).copyWith(
    primary: primary,
    onPrimary: dark ? darker(0.7) : Colors.white,
    primaryContainer: Color.alphaBlend(primary.withValues(alpha: dark ? 0.24 : 0.15), card),
    onPrimaryContainer: dark ? lighter(0.8) : darker(0.25),
    surface: card,
    onSurface: dark ? const Color(0xFFEEF1F6) : const Color(0xFF1B1F27),
    onSurfaceVariant: dark ? const Color(0xFFAAB3C1) : const Color(0xFF565E6C),
    outlineVariant: dark ? const Color(0xFF343B47) : const Color(0xFFDDE2EA),
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? const Color(0xFF12151B) : const Color(0xFFF3F5F9),
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? darker(0.4) : color,
      foregroundColor: Colors.white,
      scrolledUnderElevation: 0,
      toolbarHeight: 60,
      titleTextStyle: const TextStyle(
        fontFamily: 'Roboto',
        fontSize: 21,
        fontWeight: FontWeight.w500,
        color: Colors.white,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    drawerTheme: DrawerThemeData(backgroundColor: card, shape: const RoundedRectangleBorder(), width: 296),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      iconSize: 32,
      sizeConstraints: const BoxConstraints.tightFor(width: 60, height: 60),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
