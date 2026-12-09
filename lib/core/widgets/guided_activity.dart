import 'package:material_ui/material_ui.dart';

import '../constants/theme.dart';
import '../models/activities.dart';
import '../services/app_state.dart';
import 'activity_frame.dart';
import 'celebration.dart';
import 'step_runner.dart';

/// A narrated, step-by-step physical activity. The screen sleeps during
/// physical steps (UR-03) and the parent confirms with a big bottom button
/// (UR-04). Used by the Scavenger Hunt and Animal Moves modules.
class GuidedActivity extends StatefulWidget {
  const GuidedActivity({super.key, required this.activity, required this.icon, this.rhythmAsset});
  final Activity activity;
  final IconData icon;
  /// Optional soft rhythm played under timed steps (e.g. pond water for the frog).
  final String? rhythmAsset;
  @override
  State<GuidedActivity> createState() => _GuidedActivityState();
}

class _GuidedActivityState extends State<GuidedActivity> {
  StepRunner? _runner;

  void _start() {
    final app = AppScope.of(context);
    final r = StepRunner(app, widget.activity.steps, finishChime: false)..addListener(_onStep);
    setState(() => _runner = r);
    r.start();
    if (widget.rhythmAsset != null) {
      _rhythmOn = true;
      app.audio.playLoop(widget.rhythmAsset!, volume: 0.35).catchError((_) {});
    }
  }

  bool _rhythmOn = false;
  late final _audio = AppScope.of(context).audio;

  void _onStep() {
    final r = _runner!;
    if (r.finished && _rhythmOn) {
      _rhythmOn = false;
      _audio.stopLoop().catchError((_) {});
    }
    setState(() {});
    if (r.finished && !_celebrated) {
      _celebrated = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) completeActivity(context, widget.activity, onAgain: _again);
      });
    }
  }

  bool _celebrated = false;

  void _again() {
    _runner?.dispose();
    _celebrated = false;
    _start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audio; // capture before dispose
  }

  @override
  void dispose() {
    _runner?.dispose();
    if (_rhythmOn) _audio.stopLoop().catchError((_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final r = _runner;
    final a = widget.activity;
    Widget? bottom;
    if (r == null) {
      bottom = BigBottomButton(label: s.start, icon: Icons.play_arrow_rounded, onPressed: _start);
    } else if (r.finished) {
      bottom = BigBottomButton(label: s.done, onPressed: () => Navigator.of(context).maybePop());
    } else if (r.waitingForParent) {
      bottom = BigBottomButton(label: s.found, onPressed: r.advance);
    }
    return ActivityFrame(
      activity: a,
      sleepActive: r != null && !r.finished && r.physical,
      bottom: bottom,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(widget.icon, size: 96, color: KK.sageDark.withValues(alpha: 0.7)),
          const SizedBox(height: 16),
          if (r == null) ...[
            Text(a.benefit.of(app.lang), style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
            if (a.safety != null) ...[const SizedBox(height: 16), SafetyNote(text: a.safety!.of(app.lang))],
          ] else if (r.finished)
            Text(s.welldone, style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center)
          else ...[
            Text(r.current!.say.of(app.lang),
                key: const Key('step-text'), style: Theme.of(context).textTheme.titleLarge, textAlign: TextAlign.center),
            if (r.secondsLeft > 0) ...[
              const SizedBox(height: 16),
              Text('${r.secondsLeft}', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
            ],
            const SizedBox(height: 24),
            Text(s.screenSleepHint, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}
