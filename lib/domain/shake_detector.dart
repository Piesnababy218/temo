import 'dart:math';

/// Raw accelerometer values include gravity. Require a strong movement,
/// a quiet sample before the next gesture, and a cooldown after answering.
class ShakeDetector {
  final double thresholdG;
  final Duration cooldown;
  DateTime? _lastTrigger;
  DateTime? _enabledAt;
  bool _quiet = false;
  ShakeDetector({this.thresholdG = 2.7, this.cooldown = const Duration(milliseconds: 1000)});
  void arm(DateTime now) { _enabledAt = now; _quiet = false; }
  void disarm() { _enabledAt = null; _quiet = false; }
  bool sample(double x, double y, double z, DateTime now) {
    if (_enabledAt == null || !x.isFinite || !y.isFinite || !z.isFinite) return false;
    final g = sqrt(x*x + y*y + z*z) / 9.80665;
    if (g < 1.5) _quiet = true;
    if (now.difference(_enabledAt!) < const Duration(milliseconds: 500)) return false;
    if (_lastTrigger != null && now.difference(_lastTrigger!) < cooldown) return false;
    if (!_quiet || g < thresholdG) return false;
    _lastTrigger = now;
    disarm();
    return true;
  }
}
