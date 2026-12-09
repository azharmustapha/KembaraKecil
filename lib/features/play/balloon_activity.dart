import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/i18n/voice.dart';
import '../../core/models/activities.dart';
import '../../core/models/age_band.dart';
import '../../core/services/app_state.dart';
import '../../core/widgets/activity_frame.dart';
import '../../core/widgets/celebration.dart';

/// Pop Belon: tap balloons floating up. Three rounds with more balloons each.
class BalloonActivity extends StatefulWidget {
  const BalloonActivity({super.key, required this.activity, this.seed});
  final Activity activity;
  final int? seed;
  @override
  State<BalloonActivity> createState() => BalloonActivityState();
}

class Balloon {
  Balloon(this.x, this.y, this.speed, this.color);
  double x, y;
  final double speed; // screen heights per second
  final Color color;
  double popAge = -1; // >= 0 while bursting
}

class BalloonActivityState extends State<BalloonActivity> with SingleTickerProviderStateMixin {
  late final math.Random _rnd = math.Random(widget.seed);
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  final List<Balloon> _balloons = [];
  int _level = 1;
  int _popped = 0;
  int _spawned = 0;
  bool _busy = false;
  late List<int> _counts;
  bool _init = false;

  static const _colors = [
    Color(0xFFEE7F5B), Color(0xFFF6C453), Color(0xFF7CC3A0), Color(0xFF7FA7E8), Color(0xFFC59BE8), Color(0xFFF49AB4),
  ];

  int get _target => _counts[_level - 1];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    final app = AppScope.of(context);
    _counts = app.band.index <= AgeBand.comel.index ? const [4, 6, 8] : const [6, 9, 12];
    app.audio.say(V.balloonIntro.of(app.lang));
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _spawn() {
    _spawned++;
    _balloons.add(Balloon(
      0.12 + _rnd.nextDouble() * 0.76,
      1.1 + _rnd.nextDouble() * 0.3,
      0.07 + _rnd.nextDouble() * 0.06 + _level * 0.015,
      _colors[_rnd.nextInt(_colors.length)],
    ));
  }

  void _tick(Duration now) {
    final dt = ((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.1);
    _last = now;
    if (_busy) return;
    setState(() {
      while (_spawned < _target && _balloons.where((b) => b.popAge < 0).length < 4) {
        _spawn();
      }
      for (final b in _balloons) {
        if (b.popAge >= 0) {
          b.popAge += dt;
        } else {
          b.y -= b.speed * dt;
          if (b.y < -0.2) b.y = 1.15; // floats round again, never lost
        }
      }
      _balloons.removeWhere((b) => b.popAge > 0.35);
    });
  }

  void _tap(Offset local, Size size) {
    if (_busy) return;
    for (final b in _balloons.reversed) {
      if (b.popAge >= 0) continue;
      final c = Offset(b.x * size.width, b.y * size.height);
      if ((local - c).distance < size.width * 0.13) {
        setState(() {
          b.popAge = 0;
          _popped++;
        });
        AppScope.of(context).audio.playOnce('assets/audio/ambient/chime.wav');
        if (_popped >= _target) _roundDone();
        return;
      }
    }
  }

  Future<void> _roundDone() async {
    _busy = true;
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    if (_level < 3) {
      await celebrateLevel(context, nextLevel: _level + 1, levels: 3);
      if (!mounted) return;
      setState(() {
        _level++;
        _reset();
      });
    } else {
      await completeActivity(context, widget.activity, onAgain: () => setState(() {
            _level = 1;
            _reset();
          }));
    }
  }

  void _reset() {
    _balloons.clear();
    _popped = 0;
    _spawned = 0;
    _busy = false;
  }

  /// For tests: pop one balloon without needing its position.
  @visibleForTesting
  void popOne() {
    final b = _balloons.where((b) => b.popAge < 0).firstOrNull;
    if (b == null) return;
    setState(() {
      b.popAge = 0;
      _popped++;
    });
    if (_popped >= _target) _roundDone();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    return ActivityFrame(
      activity: widget.activity,
      child: Column(children: [
        LevelDots(level: _level, levels: 3),
        Text(s.popped(_popped, _target), key: const Key('balloon-count'), style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Expanded(
          child: LayoutBuilder(builder: (context, box) {
            final size = box.biggest;
            return GestureDetector(
              key: const Key('balloon-sky'),
              onTapDown: (d) => _tap(d.localPosition, size),
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFCDE8F7), Color(0xFFF1F8FC)],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: CustomPaint(painter: _BalloonPainter(List.of(_balloons)), child: const SizedBox.expand()),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
      ]),
    );
  }
}

class _BalloonPainter extends CustomPainter {
  _BalloonPainter(this.balloons);
  final List<Balloon> balloons;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width * 0.1;
    for (final b in balloons) {
      final c = Offset(b.x * size.width, b.y * size.height);
      if (b.popAge >= 0) {
        // burst: little lines flying out
        final t = b.popAge / 0.35;
        final p = Paint()
          ..color = b.color.withValues(alpha: 1 - t)
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          final d = Offset(math.cos(a), math.sin(a));
          canvas.drawLine(c + d * r * (0.4 + t), c + d * r * (0.8 + t * 1.4), p);
        }
        continue;
      }
      final string = Path()
        ..moveTo(c.dx, c.dy + r * 1.2)
        ..quadraticBezierTo(c.dx - r * 0.3, c.dy + r * 1.8, c.dx + r * 0.1, c.dy + r * 2.4);
      canvas.drawPath(
          string,
          Paint()
            ..color = const Color(0x664A3F35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2);
      canvas.drawOval(Rect.fromCenter(center: c, width: r * 2, height: r * 2.4), Paint()..color = b.color);
      final knot = Path()
        ..moveTo(c.dx - r * 0.15, c.dy + r * 1.3)
        ..lineTo(c.dx + r * 0.15, c.dy + r * 1.3)
        ..lineTo(c.dx, c.dy + r * 1.15)
        ..close();
      canvas.drawPath(knot, Paint()..color = b.color);
      canvas.drawOval(Rect.fromCenter(center: c.translate(-r * 0.4, -r * 0.5), width: r * 0.45, height: r * 0.7),
          Paint()..color = Colors.white.withValues(alpha: 0.45));
    }
  }

  @override
  bool shouldRepaint(_BalloonPainter old) => true;
}
