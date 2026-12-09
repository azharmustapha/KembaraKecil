import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/theme.dart';
import '../../core/models/activities.dart';
import '../../core/services/app_state.dart';
import '../../core/utils/level_detectors.dart';
import '../../core/i18n/voice.dart';
import '../../core/widgets/activity_frame.dart';
import '../../core/widgets/celebration.dart';
import 'mic_game.dart';

/// Tiup Lilin Hari Jadi: three rounds with 1, 2, then 3 candles. Each short
/// strong puff blows out one candle.
class CandleActivity extends StatefulWidget {
  const CandleActivity({super.key, required this.activity});
  final Activity activity;
  @override
  State<CandleActivity> createState() => _CandleActivityState();
}

class _CandleActivityState extends State<CandleActivity> with MicGame {
  BlowDetector? _detector;
  double _flicker = 0;
  int _level = 1;
  int _lit = 1;
  bool _spoke = false;
  Duration _quietUntil = Duration.zero;

  int get _levels => widget.activity.levels;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_spoke) {
      _spoke = true;
      final app = AppScope.of(context);
      app.audio.say(V.candleIntro.of(app.lang));
    }
  }

  @override
  void onCalibrated(double floor) => _detector = BlowDetector(floorDb: floor);

  @override
  void onLevel(double dbfs, Duration at) {
    final d = _detector!;
    if (at < _quietUntil) return; // let one puff finish before the next candle
    final blown = d.add(dbfs, at);
    setState(() => _flicker = d.strength(dbfs));
    if (!blown) return;
    d.reset();
    _quietUntil = at + const Duration(milliseconds: 600);
    final app = AppScope.of(context);
    setState(() {
      _lit--;
      _flicker = 0;
    });
    if (_lit > 0) {
      sayMuted(V.candleOut.of(app.lang));
      return;
    }
    setState(() => phase = MicPhase.won);
    _roundDone();
  }

  Future<void> _roundDone() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    if (_level < _levels) {
      await celebrateLevel(context, nextLevel: _level + 1, levels: _levels);
      if (!mounted) return;
      final app = AppScope.of(context);
      setState(() {
        _level++;
        _lit = _level;
        phase = MicPhase.playing;
      });
      _detector?.reset();
      sayMuted((_level == 2 ? V.candle2 : V.candle3).of(app.lang));
    } else {
      await completeActivity(context, widget.activity, onAgain: _restart);
    }
  }

  void _restart() {
    _detector?.reset();
    final app = AppScope.of(context);
    setState(() {
      _level = 1;
      _lit = 1;
      _flicker = 0;
      phase = MicPhase.playing;
    });
    sayMuted(V.candleIntro.of(app.lang));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    final out = phase == MicPhase.won;
    return ActivityFrame(
      activity: widget.activity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LevelDots(level: _level, levels: _levels),
          Text(s.level(_level, _levels), key: const Key('level-label')),
          Expanded(
            child: CustomPaint(
              key: const Key('candle'),
              painter: _CandlePainter(
                candles: _level,
                lit: _lit,
                flicker: _flicker,
                progress: _detector?.progress ?? 0,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 12),
          if (phase == MicPhase.playing)
            Text(s.blowNow, style: Theme.of(context).textTheme.headlineMedium),
          if (out) Text(s.welldone, style: Theme.of(context).textTheme.headlineMedium),
          MicStatus(phase: phase, onAllow: startMic),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _CandlePainter extends CustomPainter {
  _CandlePainter({required this.candles, required this.lit, required this.flicker, required this.progress});
  final int candles;
  final int lit;
  final double flicker;
  final double progress;

  static const _colors = [KK.sage, Color(0xFF7FA7E8), Color(0xFFF49AB4)];

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final base = size.height * 0.85;
    // cake
    final cake = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, base), width: size.width * 0.8, height: size.height * 0.22),
      const Radius.circular(24),
    );
    canvas.drawRRect(cake, Paint()..color = const Color(0xFFE9C9B4));
    canvas.drawRRect(cake.deflate(10), Paint()..color = const Color(0xFFF2DCCB));
    for (var i = 0; i < 7; i++) {
      canvas.drawCircle(Offset(cake.left + 24 + i * (cake.width - 48) / 6, cake.top + 14), 6,
          Paint()..color = _colors[i % 3].withValues(alpha: 0.7));
    }
    final ch = size.height * 0.26;
    final gap = size.width * 0.2;
    for (var i = 0; i < candles; i++) {
      final x = cx + (i - (candles - 1) / 2) * gap;
      final candle = Rect.fromLTWH(x - 13, base - size.height * 0.11 - ch, 26, ch);
      canvas.drawRRect(RRect.fromRectAndRadius(candle, const Radius.circular(8)), Paint()..color = _colors[i % 3]);
      final top = Offset(x, candle.top);
      canvas.drawLine(top, top.translate(0, -12), Paint()..color = KK.bark..strokeWidth = 3);
      final isLit = i < lit;
      if (!isLit) {
        final smoke = Paint()
          ..color = KK.bark.withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round;
        final path = Path()..moveTo(x, top.dy - 14);
        for (var k = 1; k <= 3; k++) {
          path.quadraticBezierTo(x + (k.isOdd ? 14 : -14), top.dy - 14 - k * 16 + 8, x, top.dy - 14 - k * 16);
        }
        canvas.drawPath(path, smoke);
        continue;
      }
      // The last lit candle is the one being blown: it bends and shrinks.
      final active = i == lit - 1;
      final p = active ? progress : 0.0;
      final h = 62 * (1 - 0.6 * p);
      final lean = active ? 26 * flicker : 0.0;
      final flame = Path()
        ..moveTo(x, top.dy - 10)
        ..quadraticBezierTo(x - 22, top.dy - 10 - h * 0.4, x + lean, top.dy - 10 - h)
        ..quadraticBezierTo(x + 22, top.dy - 10 - h * 0.4, x, top.dy - 10);
      canvas.drawPath(flame, Paint()..color = const Color(0xFFF2B35B).withValues(alpha: 0.85));
      canvas.drawCircle(Offset(x + lean * 0.3, top.dy - 10 - h * 0.3), math.max(5, 10 * (1 - p)),
          Paint()..color = const Color(0xFFFFE3A3));
    }
  }

  @override
  bool shouldRepaint(_CandlePainter old) =>
      old.flicker != flicker || old.lit != lit || old.progress != progress || old.candles != candles;
}
