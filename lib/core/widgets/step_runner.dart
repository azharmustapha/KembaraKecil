import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/activities.dart';
import '../services/app_state.dart';

/// Plays an activity's narrated steps in order. A step with seconds == 0 waits
/// for [advance] (the parent's "Dah Jumpa!" tap); others advance on a timer.
class StepRunner extends ChangeNotifier {
  StepRunner(this.app, this.steps, {this.finishChime = true});
  final bool finishChime;
  final AppState app;
  final List<ActivityStep> steps;

  int index = -1;
  int secondsLeft = 0;
  bool finished = false;
  Timer? _timer;

  ActivityStep? get current => index >= 0 && index < steps.length ? steps[index] : null;
  bool get waitingForParent => current != null && current!.seconds == 0;
  bool get physical => current?.dim ?? false;

  void start() => _go(0);

  void advance() {
    if (finished) return;
    _go(index + 1);
  }

  void _go(int i) {
    _timer?.cancel();
    if (i >= steps.length) {
      finished = true;
      index = steps.length;
      notifyListeners();
      if (finishChime) app.audio.playOnce('assets/audio/ambient/chime.wav');
      return;
    }
    index = i;
    final step = steps[i];
    secondsLeft = step.seconds;
    notifyListeners();
    app.audio.say(step.say.of(app.lang));
    if (step.seconds > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        secondsLeft--;
        if (secondsLeft <= 0) {
          _go(index + 1);
        } else {
          notifyListeners();
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    app.audio.stopSpeaking();
    super.dispose();
  }
}
