import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/i18n/voice.dart';
import '../../core/models/activities.dart';
import '../../core/services/app_state.dart';
import '../../core/widgets/activity_frame.dart';
import '../../core/widgets/celebration.dart';

/// Teka Bayang: a black shadow appears; tap the picture that matches.
/// Three rounds with 2, 3, then 4 choices.
class ShadowActivity extends StatefulWidget {
  const ShadowActivity({super.key, required this.activity, this.seed});
  final Activity activity;
  final int? seed;
  @override
  State<ShadowActivity> createState() => ShadowActivityState();
}

const shadowPool = ['🐘', '🦒', '🐢', '🐟', '🐇', '🦋', '🐓', '🐈', '🐄', '🦆', '🐌', '🦀'];

class ShadowActivityState extends State<ShadowActivity> {
  late final math.Random _rnd = math.Random(widget.seed);
  int _level = 1;
  late String _target;
  late List<String> _choices;
  String? _wrong;
  bool _solved = false;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    _deal();
    final app = AppScope.of(context);
    app.audio.say(V.shadowIntro.of(app.lang));
  }

  void _deal() {
    final pool = List.of(shadowPool)..shuffle(_rnd);
    _choices = pool.take(_level + 1).toList();
    _target = _choices[_rnd.nextInt(_choices.length)];
    _wrong = null;
    _solved = false;
  }

  Future<void> _pick(String e) async {
    if (_solved) return;
    final app = AppScope.of(context);
    if (e != _target) {
      setState(() => _wrong = e);
      app.audio.say(V.shadowTry.of(app.lang));
      return;
    }
    setState(() => _solved = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    if (_level < 3) {
      await celebrateLevel(context, nextLevel: _level + 1, levels: 3);
      if (!mounted) return;
      setState(() {
        _level++;
        _deal();
      });
    } else {
      await completeActivity(context, widget.activity, onAgain: () => setState(() {
            _level = 1;
            _deal();
          }));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    return ActivityFrame(
      activity: widget.activity,
      child: Column(children: [
        LevelDots(level: _level, levels: 3),
        Text(s.whoseShadow, style: Theme.of(context).textTheme.titleLarge),
        Expanded(
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: _solved
                  ? Text(_target, key: const Key('shadow-solved'), style: const TextStyle(fontSize: 150))
                  : ColorFiltered(
                      key: Key('shadow-$_target'),
                      colorFilter: const ColorFilter.mode(Color(0xFF3A3A48), BlendMode.srcIn),
                      child: Text(_target, style: const TextStyle(fontSize: 150)),
                    ),
            ),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final e in _choices)
              GestureDetector(
                key: Key('choice-$e'),
                onTap: () => _pick(e),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 110,
                  height: 110,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: e == _wrong ? const Color(0xFFF7D3CB) : Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                        color: _solved && e == _target ? const Color(0xFF5DBB63) : Colors.transparent, width: 4),
                  ),
                  child: Text(e, style: const TextStyle(fontSize: 60)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
      ]),
    );
  }
}
