/// Pure microphone-level logic (UR-02). Input is dBFS amplitude samples
/// (0 = loudest, about -160 = silence) with timestamps. No audio is stored.
library;

import 'dart:math' as math;

/// Learns the room's background level during a short quiet calibration.
class NoiseFloorCalibrator {
  NoiseFloorCalibrator({this.duration = const Duration(milliseconds: 1000)});

  final Duration duration;
  final List<double> _samples = [];
  Duration? _start;

  /// Returns true once enough time has passed.
  bool add(double dbfs, Duration at) {
    _start ??= at;
    if (dbfs.isFinite) _samples.add(dbfs);
    return at - _start! >= duration;
  }

  /// Median of the samples, clamped to a sensible range. Defaults to -50 dBFS.
  double get floor {
    if (_samples.isEmpty) return -50;
    final s = [..._samples]..sort();
    return s[s.length ~/ 2].clamp(-70.0, -25.0);
  }
}

/// Smooths short spikes so a cough or a tap does not count as a blow.
class LevelSmoother {
  LevelSmoother({this.alpha = 0.5});
  final double alpha;
  double? _value;

  double add(double dbfs) {
    final v = dbfs.isFinite ? dbfs : -160.0;
    _value = _value == null ? v : alpha * v + (1 - alpha) * _value!;
    return _value!;
  }
}

/// Detects a strong breath on the microphone: the level must stay at least
/// [marginDb] above the noise floor for [needed] in total. Short dips under
/// [gapTolerance] do not reset progress.
class BlowDetector {
  BlowDetector({
    required this.floorDb,
    this.marginDb = 18,
    this.needed = const Duration(milliseconds: 400),
    this.gapTolerance = const Duration(milliseconds: 200),
  });

  final double floorDb;
  final double marginDb;
  final Duration needed;
  final Duration gapTolerance;

  Duration _accumulated = Duration.zero;
  Duration? _last;
  Duration? _lastLoud;
  bool _done = false;

  double get threshold => floorDb + marginDb;

  /// 0..1 progress toward a completed blow.
  double get progress =>
      (_accumulated.inMicroseconds / needed.inMicroseconds).clamp(0.0, 1.0);

  bool get done => _done;

  /// 0..1 strength of the current sample above the threshold, for visuals.
  double strength(double dbfs) =>
      ((dbfs - threshold) / 15).clamp(0.0, 1.0);

  /// Feed one sample. Returns true on the sample that completes the blow.
  bool add(double dbfs, Duration at) {
    if (_done) return false;
    final last = _last;
    _last = at;
    final loud = dbfs >= threshold;
    if (loud) {
      if (last != null && _lastLoud != null && at - _lastLoud! <= gapTolerance) {
        _accumulated += at - last;
      }
      _lastLoud = at;
    } else if (_lastLoud != null && at - _lastLoud! > gapTolerance) {
      _accumulated = Duration.zero;
      _lastLoud = null;
    }
    if (_accumulated >= needed) {
      _done = true;
      return true;
    }
    return false;
  }

  void reset() {
    _accumulated = Duration.zero;
    _last = null;
    _lastLoud = null;
    _done = false;
  }
}

/// Detects a sustained voice ("Aaaa") held for [needed] without a break
/// longer than [gapTolerance] (UR: Burung Hantu, 1.5 s).
class SustainedVoiceDetector {
  SustainedVoiceDetector({
    required this.floorDb,
    this.marginDb = 12,
    this.needed = const Duration(milliseconds: 1500),
    this.gapTolerance = const Duration(milliseconds: 250),
  });

  final double floorDb;
  final double marginDb;
  final Duration needed;
  final Duration gapTolerance;

  Duration? _runStart;
  Duration? _lastLoud;
  Duration _held = Duration.zero;
  bool _done = false;

  double get threshold => floorDb + marginDb;
  bool get done => _done;
  double get progress =>
      (_held.inMicroseconds / needed.inMicroseconds).clamp(0.0, 1.0);

  bool add(double dbfs, Duration at) {
    if (_done) return false;
    if (dbfs >= threshold) {
      if (_runStart == null ||
          (_lastLoud != null && at - _lastLoud! > gapTolerance)) {
        _runStart = at;
      }
      _lastLoud = at;
      _held = at - _runStart!;
    } else if (_lastLoud != null && at - _lastLoud! > gapTolerance) {
      _runStart = null;
      _lastLoud = null;
      _held = Duration.zero;
    }
    if (_held >= needed) {
      _done = true;
      return true;
    }
    return false;
  }

  void reset() {
    _runStart = null;
    _lastLoud = null;
    _held = Duration.zero;
    _done = false;
  }
}

/// Converts a linear 0..1 peak to dBFS. Used by tests and fallbacks.
double toDbfs(double linear) =>
    linear <= 0 ? -160 : 20 * math.log(linear) / math.ln10;
