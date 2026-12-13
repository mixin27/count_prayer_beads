/// Active time of a session: banked milliseconds plus the running span.
/// Pure so it can be tested without timers.
class SessionClock {
  const SessionClock({this.activeMs = 0, this.resumedAt});

  final int activeMs;

  /// Start of the running span; null while paused.
  final DateTime? resumedAt;

  bool get running => resumedAt != null;

  Duration elapsed(DateTime now) {
    final r = resumedAt;
    final span = r == null ? 0 : now.difference(r).inMilliseconds;
    return Duration(milliseconds: activeMs + (span < 0 ? 0 : span));
  }

  SessionClock pause(DateTime at) =>
      running ? SessionClock(activeMs: elapsed(at).inMilliseconds) : this;

  SessionClock resume(DateTime at) =>
      running ? this : SessionClock(activeMs: activeMs, resumedAt: at);
}

/// `mm:ss`, or `h:mm:ss` from one hour.
String formatElapsed(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}
