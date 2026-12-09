import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/theme.dart';
import '../../core/i18n/voice.dart';
import '../../core/models/activities.dart';
import '../../core/models/age_band.dart';
import '../../core/services/app_state.dart';
import '../../core/widgets/activity_frame.dart';
import '../../core/widgets/celebration.dart';

/// Kad Memori: turn two cards at a time to find matching pairs. Three rounds
/// with more pairs each (2, 3, 4 for age 4–5; 3, 4, 6 for 6+).
class MemoryActivity extends StatefulWidget {
  const MemoryActivity({super.key, required this.activity, this.seed});
  final Activity activity;
  final int? seed;
  @override
  State<MemoryActivity> createState() => MemoryActivityState();
}

const memoryPool = ['🍎', '🍌', '🍉', '🥭', '🍓', '🍇', '🥥', '🍍'];

class MemoryActivityState extends State<MemoryActivity> {
  late final math.Random _rnd = math.Random(widget.seed);
  int _level = 1;
  late List<int> _pairs;
  List<String> cards = [];
  final Set<int> _matched = {};
  final List<int> _open = [];
  bool _wait = false;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    final app = AppScope.of(context);
    _pairs = app.band == AgeBand.pengembara ? const [3, 4, 6] : const [2, 3, 4];
    _deal();
    app.audio.say(V.memoryIntro.of(app.lang));
  }

  void _deal() {
    final pick = (List.of(memoryPool)..shuffle(_rnd)).take(_pairs[_level - 1]);
    cards = [...pick, ...pick]..shuffle(_rnd);
    _matched.clear();
    _open.clear();
    _wait = false;
  }

  Future<void> _flip(int i) async {
    if (_wait || _matched.contains(i) || _open.contains(i)) return;
    setState(() => _open.add(i));
    if (_open.length < 2) return;
    final a = _open[0], b = _open[1];
    if (cards[a] == cards[b]) {
      AppScope.of(context).audio.playOnce('assets/audio/ambient/chime.wav');
      setState(() {
        _matched.addAll([a, b]);
        _open.clear();
      });
      if (_matched.length == cards.length) await _roundDone();
    } else {
      _wait = true;
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      setState(() {
        _open.clear();
        _wait = false;
      });
    }
  }

  Future<void> _roundDone() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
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
    final n = cards.length;
    final cols = n <= 4 ? 2 : (n <= 9 ? 3 : 4);
    return ActivityFrame(
      activity: widget.activity,
      child: Column(children: [
        LevelDots(level: _level, levels: 3),
        Text(s.findPairs, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Expanded(
          child: Center(
            child: GridView.count(
              shrinkWrap: true,
              crossAxisCount: cols,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                for (var i = 0; i < n; i++)
                  GestureDetector(
                    key: Key('card-$i'),
                    onTap: () => _flip(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _matched.contains(i)
                            ? const Color(0xFFD6EDC9)
                            : (_open.contains(i) ? Colors.white : KK.terracotta),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _matched.contains(i) || _open.contains(i) ? cards[i] : '❓',
                        style: TextStyle(fontSize: cols == 2 ? 56 : 40),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
      ]),
    );
  }
}
