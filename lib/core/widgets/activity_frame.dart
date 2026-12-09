import 'package:material_ui/material_ui.dart';

import '../constants/theme.dart';
import '../models/activities.dart';
import '../services/app_state.dart';
import 'screen_sleep.dart';

/// Shared calm layout for every activity: title, close button, optional
/// safety note, and Screen-Sleep for physical phases.
class ActivityFrame extends StatelessWidget {
  const ActivityFrame({
    super.key,
    required this.activity,
    required this.child,
    this.sleepActive = false,
    this.bottom,
    this.dark = false,
  });

  final Activity activity;
  final Widget child;
  final bool sleepActive;
  final Widget? bottom;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final fg = dark ? KK.sand : KK.bark;
    return ScreenSleep(
      active: sleepActive,
      child: Scaffold(
        backgroundColor: dark ? KK.night : KK.sand,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        activity.title.of(app.lang),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(color: fg),
                      ),
                    ),
                    IconButton(
                      tooltip: app.s.close,
                      iconSize: 32,
                      color: fg,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
                Expanded(child: child),
                ?bottom,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A short note for the adult before a physical activity.
class SafetyNote extends StatelessWidget {
  const SafetyNote({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KK.terracotta.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.shield_outlined, color: KK.terracotta),
          const SizedBox(width: 10),
          Expanded(child: Text('${s.adultFirst}: $text')),
        ],
      ),
    );
  }
}

/// Big bottom-zone button for one-handed use (UR-04).
class BigBottomButton extends StatelessWidget {
  const BigBottomButton({super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 84,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon ?? Icons.check_rounded, size: 32),
        label: Text(label, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        style: FilledButton.styleFrom(
          backgroundColor: KK.terracotta,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(42)),
        ),
      ),
    );
  }
}

/// Level progress as dots: filled for done and current levels.
class LevelDots extends StatelessWidget {
  const LevelDots({super.key, required this.level, required this.levels});
  final int level;
  final int levels;

  @override
  Widget build(BuildContext context) {
    if (levels <= 1) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 1; i <= levels; i++)
          Padding(
            padding: const EdgeInsets.all(4),
            child: Text(i < level ? '⭐' : (i == level ? '🌟' : '⚪'), style: const TextStyle(fontSize: 26)),
          ),
      ],
    );
  }
}
