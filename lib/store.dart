import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'alarm.dart';
import 'format.dart';
import 'models.dart';

const presetColors = {
  'Green': Color(0xFF2E7D32),
  'Orange': Color(0xFFEF6C00),
  'Yellow': Color(0xFFF9A825),
  'Purple': Color(0xFF6A1B9A),
  'Teal': Color(0xFF00838F),
  'Red': Color(0xFFC62828),
  'Blue': Color(0xFF1565C0),
};

const themeColors = {
  'Blue': Color(0xFF1565C0),
  'Teal': Color(0xFF00796B),
  'Green': Color(0xFF2E7D32),
  'Orange': Color(0xFFC75000),
  'Red': Color(0xFFC62828),
  'Purple': Color(0xFF6A1B9A),
};

const _starters = [('Tea', 4), ('Pasta', 11), ('Eggs', 6), ('Rice', 18), ('Bread proving', 90), ('Roast chicken', 80)];

/// Everything the app remembers. Each change is saved on the phone at once.
class Store extends ChangeNotifier {
  Store(this._prefs, this._alarm, this._folder) {
    _load();
  }

  final SharedPreferences _prefs;
  final Alarm _alarm;
  final Directory _folder;

  List<RunningTimer> timers = [];
  List<Preset> presets = [];

  Color themeColor = themeColors['Blue']!;
  bool dark = false;
  bool keepAwake = true;
  bool autoStop = true;
  int ringSeconds = 3;
  bool _askedToNotify = false;

  /// False when notifications are blocked, which also blocks the alarm.
  bool canRing = true;

  /// Moves four times a second while there are timers, to refresh the screen.
  final now = ValueNotifier(DateTime.now());
  Timer? _ticker;
  final _muted = <String>{};
  int _lastId = 0;

  Directory get photoFolder => Directory('${_folder.path}/images');
  bool get blocked => _askedToNotify && !canRing;
  int? get _ring => autoStop ? ringSeconds : null;

  List<RunningTimer> get running => timers.where((t) => !t.isUp(now.value)).toList();

  /// Newest first.
  List<RunningTimer> get expired =>
      timers.where((t) => t.isUp(now.value)).toList()..sort((a, b) => b.endAt.compareTo(a.endAt));

  bool get ringing => expired.any(
    (t) => !_muted.contains(t.key) && (!autoStop || now.value.difference(t.endAt).inSeconds < ringSeconds),
  );

  // Loading and saving

  List<T>? _readList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final text = _prefs.getString(key);
    if (text == null) return null;
    try {
      return [for (final item in jsonDecode(text) as List) fromJson(item)];
    } catch (_) {
      return null;
    }
  }

  void _load() {
    timers = _readList('v2.running', RunningTimer.fromJson) ?? [];
    presets = _readList('v2.presets', Preset.fromJson) ?? _oldPresets() ?? _starterPresets();
    themeColor = Color(_prefs.getInt('v2.themeColor') ?? themeColor.toARGB32());
    dark = _prefs.getBool('v2.dark') ?? dark;
    keepAwake = _prefs.getBool('v2.keepAwake') ?? keepAwake;
    autoStop = _prefs.getBool('v2.autoStop') ?? autoStop;
    ringSeconds = _prefs.getInt('v2.ringSeconds') ?? ringSeconds;
    _askedToNotify = _prefs.getBool('v2.askedToNotify') ?? false;
    _save();
    _deleteUnusedPhotos();
    // Android forgets alarms when an app is force-stopped, so set them again.
    for (final t in running) {
      _schedule(t);
    }
    resume();
  }

  List<Preset> _starterPresets() => [
    for (final (i, (name, minutes)) in _starters.indexed)
      Preset(id: newId(), name: name, minutes: minutes, color: presetColors.values.elementAt(i)),
  ];

  /// Timers saved by version 1 of the app.
  List<Preset>? _oldPresets() {
    try {
      final old = jsonDecode(File('${_folder.path}/timers.txt').readAsStringSync()) as List;
      if (old.isEmpty) return null;
      return [
        for (final t in old)
          Preset(
            id: newId(),
            name: t['title'],
            minutes: (t['duration'] as int).clamp(1, maxMinutes),
            color: Color(int.tryParse('ff${t['color']}', radix: 16) ?? 0xFF1565C0),
            photo: t['image'] == '' ? null : t['image'],
          ),
      ];
    } catch (_) {
      return null;
    }
  }

  void _save() {
    _prefs.setString('v2.running', jsonEncode(timers));
    _prefs.setString('v2.presets', jsonEncode(presets));
    _prefs.setInt('v2.themeColor', themeColor.toARGB32());
    _prefs.setBool('v2.dark', dark);
    _prefs.setBool('v2.keepAwake', keepAwake);
    _prefs.setBool('v2.autoStop', autoStop);
    _prefs.setInt('v2.ringSeconds', ringSeconds);
    _prefs.setBool('v2.askedToNotify', _askedToNotify);
  }

  void _deleteUnusedPhotos() {
    if (!photoFolder.existsSync()) return;
    final used = {...presets.map((p) => p.photo), ...timers.map((t) => t.photo)};
    for (final file in photoFolder.listSync().whereType<File>()) {
      if (!used.contains(file.path)) file.deleteSync();
    }
  }

  void _changed() {
    _save();
    _tick();
    notifyListeners();
  }

  int newId() {
    final id = DateTime.now().millisecondsSinceEpoch & 0x3fffffff;
    return _lastId = id > _lastId ? id : _lastId + 1;
  }

  // The clock

  void _tick() {
    now.value = DateTime.now();
    if (timers.isEmpty) {
      _ticker?.cancel();
      _ticker = null;
    } else {
      _ticker ??= Timer.periodic(const Duration(milliseconds: 250), (_) => now.value = DateTime.now());
    }
  }

  void pause() {
    _ticker?.cancel();
    _ticker = null;
  }

  Future<void> resume() async {
    _tick();
    final allowed = await _alarm.isAllowed();
    if (allowed == canRing) return;
    canRing = allowed;
    notifyListeners();
  }

  // Running timers

  void _schedule(RunningTimer timer) => unawaited(_alarm.schedule(timer, ringSeconds: _ring));

  void _replace(RunningTimer timer) {
    timers = [for (final t in timers) t.id == timer.id ? timer : t];
    _schedule(timer);
    _changed();
  }

  Future<void> start({required int minutes, Preset? preset}) async {
    final timer = RunningTimer(
      id: newId(),
      name: preset?.name ?? duration(minutes),
      minutes: minutes,
      color: preset?.color,
      photo: preset?.photo,
      endAt: DateTime.now().add(Duration(minutes: minutes)),
    );
    timers = [...timers, timer];
    _schedule(timer);
    final ask = !_askedToNotify && !canRing;
    if (ask) {
      _askedToNotify = true;
      canRing = true; // No warning while Android's question is open.
    }
    _changed();
    if (ask) {
      await _alarm.askPermission();
      await resume();
    }
  }

  void Function() cancel(RunningTimer timer) {
    final index = timers.indexOf(timer);
    stop([timer]);
    return () {
      timers = [...timers]..insert(index.clamp(0, timers.length), timer);
      _schedule(timer);
      _changed();
    };
  }

  void Function() reset(RunningTimer timer) {
    _replace(timer.restart(DateTime.now()));
    return () {
      if (timers.any((t) => t.id == timer.id)) _replace(timer);
    };
  }

  void extend(RunningTimer timer, int minutes) {
    _alarm.cancel(timer.id);
    _replace(timer.restart(DateTime.now(), extraMinutes: minutes));
  }

  void stop(List<RunningTimer> stopped) {
    final ids = {for (final t in stopped) t.id};
    ids.forEach(_alarm.cancel);
    timers = timers.where((t) => !ids.contains(t.id)).toList();
    _changed();
  }

  void mute() {
    for (final t in expired) {
      _muted.add(t.key);
      _alarm.cancel(t.id);
    }
    notifyListeners();
  }

  Future<void> openAlarmSettings() => _alarm.openSettings();

  // Saved timers

  void savePreset(Preset preset) {
    final exists = presets.any((p) => p.id == preset.id);
    presets = exists ? [for (final p in presets) p.id == preset.id ? preset : p] : [...presets, preset];
    _changed();
  }

  void Function() deletePreset(Preset preset) {
    final index = presets.indexOf(preset);
    presets = [...presets]..removeAt(index);
    _changed();
    return () {
      presets = [...presets]..insert(index.clamp(0, presets.length), preset);
      _changed();
    };
  }

  void movePreset(int from, int to) {
    final moved = [...presets];
    moved.insert(to, moved.removeAt(from));
    presets = moved;
    _changed();
  }

  // Settings

  void setTheme(Color color) {
    themeColor = color;
    _changed();
  }

  void setDark(bool value) {
    dark = value;
    _changed();
  }

  void setKeepAwake(bool value) {
    keepAwake = value;
    _changed();
  }

  void setAlarm({bool? autoStop, int? ringSeconds}) {
    final before = _ring;
    this.autoStop = autoStop ?? this.autoStop;
    this.ringSeconds = (ringSeconds ?? this.ringSeconds).clamp(1, 10);
    if (_ring != before) {
      // Alarms already set still have the old sound.
      for (final t in running) {
        _schedule(t);
      }
      _alarm.forgetSound(before);
    }
    _changed();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    now.dispose();
    super.dispose();
  }
}

/// The longest timer: 23 hours and 59 minutes.
const maxMinutes = 23 * 60 + 59;
