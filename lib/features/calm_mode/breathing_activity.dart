import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/theme.dart';
import '../../core/models/activities.dart';
import '../../core/services/app_state.dart';
import '../../core/i18n/voice.dart';
import '../../core/widgets/activity_frame.dart';
import '../../core/widgets/celebration.dart';

/// Nafas Hidu Bunga, Tiup Sup: a leaf grows while breathing in (3 s) and
/// shrinks while breathing out (4 s), for six slow breaths.
class BreathingActivity extends StatefulWidget {
  const BreathingActivity({super.key, required this.activity, this.cycles = 6});
  final Activity activity;
  final int cycles;

  static const inhale = Duration(seconds: 3);
  static const exhale = Duration(seconds: 4);

  @override
  State<BreathingActivity> createState() => _BreathingActivityState();
}

class _BreathingActivityState extends State<BreathingActivity> with SingleTickerProviderStateMixin {
  late final AnimationController _leaf = AnimationController(vsync: this, lowerBound: 0.45, upperBound: 1, value: 0.45);
  bool _running = false;
  bool _inhaling = true;
  int _cycle = 0;
  bool _done = false;

  Future<void> _run() async {
    final app = AppScope.of(context);
    setState(() {
      _running = true;
      _done = false;
      _cycle = 0;
    });
    for (var i = 0; i < widget.cycles && mounted && _running; i++) {
      setState(() {
        _cycle = i + 1;
        _inhaling = true;
      });
      if (i < 2) app.audio.say(V.inhale.of(app.lang));
      await _leaf.animateTo(1, duration: BreathingActivity.inhale, curve: Curves.easeInOut);
      if (!mounted || !_running) return;
      setState(() => _inhaling = false);
      if (i < 2) app.audio.say(V.exhale.of(app.lang));
      await _leaf.animateTo(0.45, duration: BreathingActivity.exhale, curve: Curves.easeInOut);
    }
    if (!mounted) return;
    setState(() {
      _running = false;
      _done = true;
    });
    await app.audio.say(V.calmDone.of(app.lang));
    if (mounted) await completeActivity(context, widget.activity, onAgain: () => unawaited(_run()));
  }

  @override
  void dispose() {
    _running = false;
    _leaf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    return ActivityFrame(
      activity: widget.activity,
      bottom: _running
          ? null
          : BigBottomButton(
              label: _done ? s.again : s.start,
              icon: _done ? Icons.refresh_rounded : Icons.play_arrow_rounded,
              onPressed: () => unawaited(_run()),
            ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Center(
              child: ScaleTransition(
                scale: _leaf,
                child: const Icon(Icons.spa_rounded, size: 260, color: KK.sage, key: Key('leaf')),
              ),
            ),
          ),
          Text(
            _running ? (_inhaling ? s.inhale : s.exhale) : (_done ? s.welldone : ''),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          if (_running) Text('$_cycle / ${widget.cycles}'),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
