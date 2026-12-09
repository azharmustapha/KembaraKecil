import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/theme.dart';
import '../../core/i18n/voice.dart';
import '../../core/models/activities.dart';
import '../../core/services/app_state.dart';
import '../../core/widgets/activity_frame.dart';
import '../../core/widgets/celebration.dart';
import 'trace_shapes.dart';

/// Lukis Ikut Titik: trace a dotted picture with a finger. Three pictures per
/// set, chosen by age band (line, wave, circle for 2–3; heart and star for 4–5;
/// house, letter A and fish for 6+).
class TraceActivity extends StatefulWidget {
  const TraceActivity({super.key, required this.activity});
  final Activity activity;
  @override
  State<TraceActivity> createState() => _TraceActivityState();
}

class _TraceActivityState extends State<TraceActivity> {
  late List<TraceShape> _shapes;
  int _level = 1;
  late TraceProgress _progress;
  final List<List<Offset>> _trail = [];
  bool _finished = false;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    final app = AppScope.of(context);
    _shapes = traceShapesFor(app.band);
    _load();
    app.audio.say(V.traceIntro.of(app.lang));
  }

  void _load() {
    _progress = TraceProgress(_shapes[_level - 1].dots());
    _trail.clear();
    _finished = false;
  }

  Rect _area(Size size) {
    final side = math.min(size.width, size.height) * 0.92;
    return Rect.fromCenter(center: size.center(Offset.zero), width: side, height: side);
  }

  void _touch(Offset local, Size size, {bool start = false}) {
    if (_finished) return;
    final r = _area(size);
    setState(() {
      if (start || _trail.isEmpty) _trail.add([]);
      _trail.last.add(local);
      _progress.touch(P((local.dx - r.left) / r.width, (local.dy - r.top) / r.height));
    });
    if (_progress.done) _shapeDone();
  }

  Future<void> _shapeDone() async {
    setState(() => _finished = true);
    final app = AppScope.of(context);
    app.audio.say(_shapes[_level - 1].name.of(app.lang));
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    if (_level < _shapes.length) {
      await celebrateLevel(context, nextLevel: _level + 1, levels: _shapes.length);
      if (!mounted) return;
      setState(() {
        _level++;
        _load();
      });
    } else {
      await completeActivity(context, widget.activity, onAgain: () => setState(() {
            _level = 1;
            _load();
          }));
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final shape = _shapes[_level - 1];
    return ActivityFrame(
      activity: widget.activity,
      child: Column(children: [
        LevelDots(level: _level, levels: _shapes.length),
        Text(_finished ? shape.name.of(app.lang) : app.s.traceNow,
            key: const Key('trace-label'), style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Expanded(
          child: LayoutBuilder(builder: (context, box) {
            final size = box.biggest;
            return GestureDetector(
              key: const Key('trace-pad'),
              onPanStart: (d) => _touch(d.localPosition, size, start: true),
              onPanUpdate: (d) => _touch(d.localPosition, size),
              child: Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
                child: CustomPaint(
                  painter: _TracePainter(
                    dots: _progress.dots,
                    hit: _progress.hit,
                    trail: _trail,
                    area: _area(size),
                    finished: _finished,
                  ),
                  // The picture shows faintly as a hint, then fully when traced.
                  child: Center(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 600),
                      opacity: _finished ? 1 : 0.08,
                      child: Text(shape.reveal, style: const TextStyle(fontSize: 120)),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (_progress.covered / _progress.needed).clamp(0, 1),
            minHeight: 12,
            color: KK.terracotta,
            backgroundColor: KK.sandDark,
          ),
        ),
        const SizedBox(height: 8),
      ]),
    );
  }
}

class _TracePainter extends CustomPainter {
  _TracePainter({required this.dots, required this.hit, required this.trail, required this.area, required this.finished});
  final List<P> dots;
  final List<bool> hit;
  final List<List<Offset>> trail;
  final Rect area;
  final bool finished;

  Offset _at(P p) => Offset(area.left + p.x * area.width, area.top + p.y * area.height);

  @override
  void paint(Canvas canvas, Size size) {
    final todo = Paint()..color = KK.bark.withValues(alpha: finished ? 0.08 : 0.3);
    final done = Paint()..color = KK.sage.withValues(alpha: finished ? 0.3 : 1);
    for (var i = 0; i < dots.length; i++) {
      canvas.drawCircle(_at(dots[i]), hit[i] ? 9 : 7, hit[i] ? done : todo);
    }
    if (dots.isNotEmpty && !finished) {
      canvas.drawCircle(_at(dots.first), 16, Paint()..color = const Color(0xFF5DBB63));
    }
    final ink = Paint()
      ..color = KK.terracotta.withValues(alpha: finished ? 0.25 : 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final line in trail) {
      if (line.length < 2) continue;
      final path = Path()..moveTo(line.first.dx, line.first.dy);
      for (final o in line.skip(1)) {
        path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(path, ink);
    }
  }

  @override
  bool shouldRepaint(_TracePainter old) => true;
}
