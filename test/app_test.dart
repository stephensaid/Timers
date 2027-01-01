import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timers/alarm.dart';
import 'package:timers/format.dart';
import 'package:timers/main.dart';
import 'package:timers/models.dart';
import 'package:timers/store.dart';

/// Remembers what Android would have been asked to do.
class FakeAlarm implements Alarm {
  final scheduled = <int, (DateTime, int?)>{};
  bool allowed = true;
  int asked = 0;

  @override
  Future<void> init() async {}
  @override
  Future<bool> isAllowed() async => allowed;
  @override
  Future<void> askPermission() async => asked++;
  @override
  Future<void> openSettings() async {}
  @override
  Future<void> schedule(RunningTimer timer, {required int? ringSeconds}) async =>
      scheduled[timer.id] = (timer.endAt, ringSeconds);
  @override
  Future<void> cancel(int id) async => scheduled.remove(id);
  @override
  Future<void> forgetSound(int? ringSeconds) async {}
}

const colors = presetColors;

/// A saved countdown that ends [seconds] from now.
Map<String, dynamic> running(int id, String name, int minutes, int seconds, String color) => RunningTimer(
  id: id,
  name: name,
  minutes: minutes,
  color: colors[color],
  endAt: DateTime.now().add(Duration(seconds: seconds)),
).toJson();

void _repaint(RenderObject object) {
  object.markNeedsPaint();
  object.visitChildren(_repaint);
}

void main() {
  late FakeAlarm alarm;
  late Directory folder;
  late Store store;

  setUpAll(() async {
    final cache = Platform.environment['FLUTTER_ROOT'];
    final fonts = '$cache/bin/cache/artifacts/material_fonts';
    Future<ByteData> font(String name) async => ByteData.sublistView(File('$fonts/$name').readAsBytesSync());
    await (FontLoader('Roboto')
          ..addFont(font('Roboto-Regular.ttf'))
          ..addFont(font('Roboto-Medium.ttf')))
        .load();
    await (FontLoader('FlutterTest')..addFont(font('Roboto-Medium.ttf'))).load();
    await (FontLoader('MaterialIcons')..addFont(font('MaterialIcons-Regular.otf'))).load();
  });

  setUp(() {
    alarm = FakeAlarm();
    folder = Directory.systemTemp.createTempSync('timers');
  });
  tearDown(() => folder.deleteSync(recursive: true));

  Future<Store> open(
    WidgetTester tester, {
    Map<String, Object> saved = const {},
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(saved);
    store = Store(await SharedPreferences.getInstance(), alarm, folder);
    await tester.pumpWidget(TimersApp(store));
    await tester.pumpAndSettle();
    return store;
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    store.dispose();
    await tester.pump(const Duration(seconds: 6));
  }

  Future<void> shot(String name) async {
    if (Platform.environment['SHOTS'] == null) return;
    debugDisableShadows = false;
    find.byType(TimersApp).evaluate().single.renderObject!.visitChildren(_repaint);
    await TestWidgetsFlutterBinding.instance.pump();
    await expectLater(find.byType(TimersApp), matchesGoldenFile('../build/shots/$name.png'));
    debugDisableShadows = true;
  }

  Finder label(String text) => find.bySemanticsLabel(text);

  Map<String, Object> saved(List<Map<String, dynamic>> timers) => {'v2.running': jsonEncode(timers)};

  test('times are written the same way everywhere', () {
    expect(clock(const Duration(milliseconds: 1)), '0:01');
    expect(clock(const Duration(minutes: 72, seconds: 9)), '1:12:09');
    expect(clock(const Duration(seconds: -3)), '0:00');
    expect(duration(90), '1 h 30 min');
    expect(duration(60), '1 h');
    expect(ago(const Duration(seconds: 75)), '1 min ago');
  });

  testWidgets('starts a saved timer and a custom one, and sets their alarms', (tester) async {
    await open(tester);
    await shot('empty');
    await tester.tap(find.byTooltip('Start a timer'));
    await tester.pumpAndSettle();
    await shot('start');
    await tester.tap(find.text('Pasta'));
    await tester.pumpAndSettle();
    expect(store.running.single.name, 'Pasta');
    final (endAt, ring) = alarm.scheduled.values.single;
    expect(endAt.difference(DateTime.now()).inSeconds, inInclusiveRange(655, 660));
    expect(ring, 3);

    await tester.tap(find.byTooltip('Start a timer'));
    await tester.pumpAndSettle();
    await tester.tap(label('One hour more'));
    await tester.tap(label('Five minutes more'));
    await tester.tap(label('One minute less'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Start'));
    await tester.pumpAndSettle();
    expect(store.running.last.minutes, 74);
    expect(store.running.last.name, '1 h 14 min');
    expect(alarm.scheduled, hasLength(2));
    await close(tester);
  });

  testWidgets('holding a time button repeats it, and time cannot go below zero', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Start a timer'));
    await tester.pumpAndSettle();
    final hold = await tester.startGesture(tester.getCenter(label('Five minutes more')));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 460));
    await tester.pump(const Duration(milliseconds: 330));
    await hold.up();
    await tester.pump();
    expect(find.text('30'), findsOneWidget);
    for (var i = 0; i < 8; i++) {
      await tester.tap(label('Five minutes less'));
    }
    await tester.pump();
    expect(find.text('00'), findsOneWidget);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Start')).onPressed, isNull);
    await close(tester);
  });

  testWidgets('reset and cancel buttons work and can be undone', (tester) async {
    await open(tester, saved: saved([running(1, 'Tea', 4, 100, 'Green'), running(2, 'Rice', 18, 700, 'Purple')]));
    final before = store.timers.first.endAt;
    await tester.tap(find.byTooltip('Reset Tea'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(store.timers.first.endAt.difference(before).inSeconds, greaterThan(130));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.timers.first.endAt.millisecondsSinceEpoch, before.millisecondsSinceEpoch);
    expect(alarm.scheduled[1]!.$1.millisecondsSinceEpoch, before.millisecondsSinceEpoch);

    await tester.tap(find.byTooltip('Cancel Tea'));
    await tester.pumpAndSettle();
    expect(find.text('Tea'), findsNothing);
    expect(alarm.scheduled.keys, [2]);
    await shot('undo');
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.timers.map((t) => t.name), ['Tea', 'Rice']);
    expect(alarm.scheduled.keys, containsAll([1, 2]));
    await close(tester);
  });

  testWidgets('one expired timer: mute, extend, stop', (tester) async {
    await open(tester, saved: saved([running(1, 'Eggs', 6, 0, 'Yellow'), running(2, 'Rice', 18, 700, 'Purple')]));
    alarm.scheduled[1] = (DateTime.now(), 3);
    await shot('expired-one');
    expect(store.ringing, isTrue);
    await tester.tap(label('Mute alarm'));
    await tester.pump();
    expect(store.ringing, isFalse);
    expect(alarm.scheduled.containsKey(1), isFalse);
    expect(store.expired, hasLength(1));

    await tester.tap(label('One minute more for Eggs'));
    await tester.pump();
    await tester.tap(label('Add 6 minutes to Eggs'));
    await tester.pumpAndSettle();
    expect(store.expired, isEmpty);
    expect(find.text('6 min extra'), findsOneWidget);
    expect(alarm.scheduled.containsKey(1), isTrue);
    await close(tester);
  });

  testWidgets('several expired timers: stop one, then all', (tester) async {
    await open(
      tester,
      saved: saved([
        running(1, 'Eggs', 6, 0, 'Yellow'),
        running(2, 'Tea', 4, -12, 'Green'),
        running(3, 'Roast chicken with potatoes', 80, -40, 'Red'),
      ]),
    );
    await shot('expired-several');
    expect(find.text('3 timers are up'), findsOneWidget);
    await tester.tap(find.text('Stop').first);
    await tester.pumpAndSettle();
    expect(find.text('2 timers are up'), findsOneWidget);
    await tester.tap(find.text('Stop all'));
    await tester.pumpAndSettle();
    expect(store.timers, isEmpty);
    await close(tester);
  });

  testWidgets('the sheet covers other screens', (tester) async {
    await open(tester, saved: saved([running(1, 'Eggs', 6, 700, 'Yellow')]));
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await shot('menu');
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await shot('settings');
    store.timers = [RunningTimer(id: 1, name: 'Eggs', minutes: 6, endAt: DateTime.now())];
    store.now.value = DateTime.now().add(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Stop'));
    await tester.pumpAndSettle();
    expect(store.timers, isEmpty);
    expect(find.text('Theme colour'), findsOneWidget);
    await close(tester);
  });

  testWidgets('saved timers: edit, add, delete, move', (tester) async {
    await open(tester);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maintain timers'));
    await tester.pumpAndSettle();
    await shot('maintain');
    await tester.tap(find.byTooltip('Edit Tea'));
    await tester.pumpAndSettle();
    await shot('edit');
    await tester.enterText(find.byType(TextField), 'Green tea');
    await tester.tap(label('One minute less'));
    await tester.tap(label('Red'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.presets.first.toJson(), containsPair('name', 'Green tea'));
    expect(store.presets.first.minutes, 3);
    expect(store.presets.first.color, colors['Red']);

    await tester.tap(find.byTooltip('Delete Pasta'));
    await tester.pumpAndSettle();
    expect(store.presets.map((p) => p.name), isNot(contains('Pasta')));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.presets[1].name, 'Pasta');

    final drag = await tester.startGesture(tester.getCenter(find.byIcon(Icons.drag_handle).first));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 8; i++) {
      await drag.moveBy(const Offset(0, 20));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await drag.up();
    await tester.pumpAndSettle();
    expect(store.presets.indexWhere((p) => p.name == 'Green tea'), greaterThan(0));
    await close(tester);
  });

  testWidgets('a new alarm length reaches timers that are already running', (tester) async {
    await open(tester, saved: saved([running(1, 'Tea', 4, 200, 'Green')]));
    expect(alarm.scheduled[1]!.$2, 3);
    store.setAlarm(ringSeconds: 7);
    expect(alarm.scheduled[1]!.$2, 7);
    store.setAlarm(autoStop: false);
    expect(alarm.scheduled[1]!.$2, isNull);
    await tester.pump();
    await close(tester);
  });

  testWidgets('asks for permission once and warns while alarms are blocked', (tester) async {
    alarm.allowed = false;
    await open(tester);
    expect(find.text('Turn on'), findsNothing);
    for (final name in ['Tea', 'Pasta']) {
      await tester.tap(find.byTooltip('Start a timer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
    }
    expect(alarm.asked, 1);
    expect(find.text('Turn on'), findsOneWidget);
    await shot('blocked');
    await close(tester);
  });

  testWidgets('timers from version 1 are kept, with their photos', (tester) async {
    Directory('${folder.path}/images').createSync();
    final photo = File('${folder.path}/images/a.jpg')..writeAsBytesSync([1]);
    final unused = File('${folder.path}/images/b.jpg')..writeAsBytesSync([1]);
    File('${folder.path}/timers.txt').writeAsStringSync(
      jsonEncode([
        {'title': 'Soup', 'duration': 25, 'image': photo.path, 'color': 'f44336', 'foreColor': 'ffffff'},
        {'title': 'Cake', 'duration': 40, 'image': '', 'color': '4caf50', 'foreColor': 'ffffff'},
      ]),
    );
    await open(tester);
    expect(store.presets.map((p) => (p.name, p.minutes, p.photo)), [('Soup', 25, photo.path), ('Cake', 40, null)]);
    expect(store.presets.first.color, const Color(0xFFF44336));
    expect(photo.existsSync(), isTrue);
    expect(unused.existsSync(), isFalse);
    await close(tester);
  });

  final many = [
    running(1, 'Tea', 4, 161, 'Green'),
    running(2, 'Pasta', 11, 425, 'Orange'),
    running(3, 'Eggs', 6, 38, 'Yellow'),
    running(4, 'Rice', 18, 740, 'Purple'),
    running(5, 'Bread proving', 90, 4329, 'Teal'),
    running(6, 'Roast chicken', 80, 3250, 'Red'),
  ];
  for (final dark in [false, true]) {
    testWidgets('home, ${dark ? 'dark' : 'light'}', (tester) async {
      await open(tester, saved: {...saved(many), 'v2.dark': dark});
      expect(find.byTooltip('Cancel Eggs'), findsOneWidget);
      await shot(dark ? 'home-dark' : 'home');
      await close(tester);
    });
  }

  testWidgets('fits a small phone with large text', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await open(tester, size: const Size(320, 568), saved: saved([running(1, 'Bread proving', 90, 4329, 'Teal')]));
    await shot('small-home');
    await tester.tap(find.byTooltip('Start a timer'));
    await tester.pumpAndSettle();
    await shot('small-start');
    await tester.tapAt(const Offset(160, 5));
    await tester.pumpAndSettle();
    store.timers = [
      for (final (i, name) in ['Eggs', 'Roast chicken'].indexed)
        RunningTimer(id: i, name: name, minutes: 6, endAt: DateTime.now()),
    ];
    store.now.value = DateTime.now().add(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await shot('small-several');
    store.stop([store.timers.first]);
    store.now.value = DateTime.now().add(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await shot('small-one');
    await close(tester);
  });
}
