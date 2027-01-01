import 'dart:ui';

/// A saved timer.
class Preset {
  const Preset({required this.id, required this.name, required this.minutes, required this.color, this.photo});

  final int id;
  final String name;
  final int minutes;
  final Color color;

  /// Path of the photo on this phone, if there is one.
  final String? photo;

  Preset.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      name = json['name'],
      minutes = json['minutes'],
      color = Color(json['color']),
      photo = json['photo'];

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'minutes': minutes,
    'color': color.toARGB32(),
    'photo': photo,
  };
}

/// A timer that is counting down, or that has run out and waits to be stopped.
/// Only the end time is stored: the time left always comes from the clock.
class RunningTimer {
  const RunningTimer({
    required this.id,
    required this.name,
    required this.minutes,
    required this.endAt,
    this.extraMinutes = 0,
    this.color,
    this.photo,
  });

  /// Also the id of its Android alarm.
  final int id;
  final String name;
  final int minutes;
  final DateTime endAt;

  /// Set when the timer was extended after it ran out.
  final int extraMinutes;
  final Color? color;
  final String? photo;

  /// One countdown. The same timer gets a new key when it is reset or extended.
  String get key => '$id:${endAt.millisecondsSinceEpoch}';

  bool isUp(DateTime now) => !endAt.isAfter(now);

  RunningTimer restart(DateTime now, {int extraMinutes = 0}) => RunningTimer(
    id: id,
    name: name,
    minutes: minutes,
    color: color,
    photo: photo,
    extraMinutes: extraMinutes,
    endAt: now.add(Duration(minutes: extraMinutes > 0 ? extraMinutes : minutes)),
  );

  RunningTimer.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      name = json['name'],
      minutes = json['minutes'],
      extraMinutes = json['extraMinutes'],
      endAt = DateTime.fromMillisecondsSinceEpoch(json['endAt']),
      color = json['color'] == null ? null : Color(json['color']),
      photo = json['photo'];

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'minutes': minutes,
    'extraMinutes': extraMinutes,
    'endAt': endAt.millisecondsSinceEpoch,
    'color': color?.toARGB32(),
    'photo': photo,
  };
}
