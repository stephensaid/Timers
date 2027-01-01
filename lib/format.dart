/// 7:05 or 1:12:09. Rounds up, so a timer shows 0:01 until the moment it ends.
String clock(Duration left) {
  final s = left.isNegative ? 0 : (left.inMilliseconds / 1000).ceil();
  String two(int n) => '$n'.padLeft(2, '0');
  final h = s ~/ 3600, m = s % 3600 ~/ 60;
  return h > 0 ? '$h:${two(m)}:${two(s % 60)}' : '$m:${two(s % 60)}';
}

/// 11 min or 1 h 30 min
String duration(int minutes) {
  final h = minutes ~/ 60, m = minutes % 60;
  return [if (h > 0) '$h h', if (m > 0 || h == 0) '$m min'].join(' ');
}

String ago(Duration time) {
  if (time.inSeconds < 5) return 'Just now';
  if (time.inSeconds < 60) return '${time.inSeconds} s ago';
  return '${duration(time.inMinutes)} ago';
}
