import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/services/app_state.dart';
import '../../core/services/mic_listener.dart';
import '../../core/utils/level_detectors.dart';

enum MicPhase { asking, denied, calibrating, playing, won }

/// Shared flow for microphone games: ask permission, learn the room's noise
/// floor for one second, then feed levels to [onLevel].
mixin MicGame<T extends StatefulWidget> on State<T> {
  MicListener? _mic;
  StreamSubscription<double>? _sub;
  final Stopwatch _clock = Stopwatch();
  MicPhase phase = MicPhase.asking;
  double floorDb = -50;
  double level = -160;

  /// Called for each level once calibrated.
  void onLevel(double dbfs, Duration at);

  /// Called when calibration finishes, before the first [onLevel].
  void onCalibrated(double floor);

  Future<void> startMic() async {
    final app = AppScope.of(context);
    _mic ??= app.micFactory();
    final ok = await _mic!.requestPermission();
    if (!mounted) return;
    if (!ok) {
      setState(() => phase = MicPhase.denied);
      return;
    }
    setState(() => phase = MicPhase.calibrating);
    final cal = NoiseFloorCalibrator();
    final smooth = LevelSmoother();
    _clock
      ..reset()
      ..start();
    final stream = await _mic!.start();
    _sub = stream.listen((raw) {
      if (!mounted) return;
      final db = smooth.add(raw);
      final at = _clock.elapsed;
      if (phase == MicPhase.calibrating) {
        if (cal.add(db, at)) {
          floorDb = cal.floor;
          onCalibrated(floorDb);
          setState(() => phase = MicPhase.playing);
        }
        return;
      }
      if (phase == MicPhase.playing && !micMuted) {
        level = db;
        onLevel(db, at);
      }
    });
  }

  /// True while the narrator talks, so the phone's own speaker is not heard
  /// as a blow or a voice.
  bool micMuted = false;

  /// Speaks [text] with the microphone ignored, then listens again.
  Future<void> sayMuted(String text) async {
    micMuted = true;
    try {
      await AppScope.of(context).audio.say(text);
      await Future<void>.delayed(const Duration(milliseconds: 300));
    } finally {
      micMuted = false;
    }
    await _mic?.resume();
  }

  Future<void> stopMic() async {
    await _sub?.cancel();
    _sub = null;
    await _mic?.stop();
  }

  @override
  void dispose() {
    stopMic();
    super.dispose();
  }
}

/// Permission and calibration messages shared by mic games.
class MicStatus extends StatelessWidget {
  const MicStatus({super.key, required this.phase, required this.onAllow});
  final MicPhase phase;
  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    final style = Theme.of(context).textTheme.bodyLarge;
    switch (phase) {
      case MicPhase.asking:
        return Column(mainAxisSize: MainAxisSize.min, children: [
          Text(s.micNeeded, style: style, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: onAllow, icon: const Icon(Icons.mic_none_rounded), label: Text(s.allowMic)),
        ]);
      case MicPhase.denied:
        return Text(s.micDenied, style: style, textAlign: TextAlign.center);
      case MicPhase.calibrating:
        return Text(s.calibrating, style: style, textAlign: TextAlign.center);
      case MicPhase.playing:
      case MicPhase.won:
        return const SizedBox.shrink();
    }
  }
}
