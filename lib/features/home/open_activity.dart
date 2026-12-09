import 'package:material_ui/material_ui.dart';

import '../../core/models/activities.dart';
import '../../core/services/app_state.dart';
import '../../core/widgets/guided_activity.dart';
import '../calm_mode/breathing_activity.dart';
import '../calm_mode/rain_activity.dart';
import '../oral_motor/candle_activity.dart';
import '../oral_motor/owl_activity.dart';
import '../play/balloon_activity.dart';
import '../play/memory_activity.dart';
import '../play/shadow_activity.dart';
import '../play/trace_activity.dart';

Widget activityScreen(Activity a) => switch (a.kind) {
      ActivityKind.candle => CandleActivity(activity: a),
      ActivityKind.owl => OwlActivity(activity: a),
      ActivityKind.scavenger => GuidedActivity(activity: a, icon: Icons.search_rounded),
      ActivityKind.animalMove => GuidedActivity(
          activity: a,
          icon: Icons.directions_run_rounded,
          rhythmAsset: a.id == 'lompat-katak' ? 'assets/audio/ambient/pond.wav' : null,
        ),
      ActivityKind.breathing => BreathingActivity(activity: a),
      ActivityKind.rain => RainActivity(activity: a),
      ActivityKind.trace => TraceActivity(activity: a),
      ActivityKind.balloons => BalloonActivity(activity: a),
      ActivityKind.shadow => ShadowActivity(activity: a),
      ActivityKind.memory => MemoryActivity(activity: a),
      ActivityKind.locked => const SizedBox.shrink(),
    };

void openActivity(BuildContext context, Activity a) {
  final app = AppScope.of(context);
  if (!a.free) {
    // UR-08: gentle lock, no sudden video ads. Preview audio comes with the Family Pass work.
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.eco_rounded, size: 48, color: Color(0xFFC9A45C)),
          const SizedBox(height: 12),
          Text(a.title.of(app.lang), style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(app.s.premiumSoon, textAlign: TextAlign.center),
          const SizedBox(height: 16),
        ]),
      ),
    );
    return;
  }
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => activityScreen(a)));
}
