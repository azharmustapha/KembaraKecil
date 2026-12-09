import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/theme.dart';
import '../../core/models/activities.dart';
import '../../core/services/app_state.dart';
import '../../core/utils/level_detectors.dart';
import '../../core/widgets/activity_frame.dart';
import 'mic_game.dart';

/// Tiup Lilin Hari Jadi: a short strong puff blows out a watercolour candle.
class CandleActivity extends StatefulWidget {
  const CandleActivity({super.key, required this.activity});
  final Activity activity;
  @override
  State<CandleActivity> createState() => _CandleActivityState();
}

class _CandleActivityState extends State<CandleActivity> with MicGame {
  BlowDetector? _detector;
  double _flicker = 0;
  int _candlesOut = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (phase == MicPhase.asking && _candlesOut == 0) {
      final app = AppScope.of(context);
      app.audio.say(app.lang == 'en'
          ? "It's a birthday! Take a deep breath and blow out the candle."
          : 'Hari jadi! Tarik nafas dalam-dalam dan tiup lilin ini.');
    }
  }

  @override
  void onCalibrated(double floor) => _detector = BlowDetector(floorDb: floor);

  @override
  void onLevel(double dbfs, Duration at) {
    final d = _detector!;
    final won = d.add(dbfs, at);
    setState(() => _flicker = d.strength(dbfs));
    if (won) {
      setState(() {
        phase = MicPhase.won;
        _candlesOut++;
      });
      final app = AppScope.of(context);
      app.audio.playOnce('assets/audio/ambient/chime.wav');
      app.audio.say(app.lang == 'en' ? 'Whoosh! Well done! Happy birthday!' : 'Fuhh! Hebat! Selamat hari jadi!');
    }
  }

  void _relight() {
    _detector?.reset();
    setState(() {
      phase = MicPhase.playing;
      _flicker = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    final out = phase == MicPhase.won;
    return ActivityFrame(
      activity: widget.activity,
      bottom: out
          ? BigBottomButton(label: s.again, icon: Icons.refresh_rounded, onPressed: _relight)
          : null,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: CustomPaint(
              key: const Key('candle'),
              painter: _CandlePainter(flicker: _flicker, out: out, progress: _detector?.progress ?? 0),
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
  _CandlePainter({required this.flicker, required this.out, required this.progress});
  final double flicker;
  final bool out;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final base = size.height * 0.85;
    // cake
    final cake = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, base), width: size.width * 0.7, height: size.height * 0.22),
      const Radius.circular(24),
    );
    canvas.drawRRect(cake, Paint()..color = const Color(0xFFE9C9B4));
    canvas.drawRRect(cake.deflate(10), Paint()..color = const Color(0xFFF2DCCB));
    // candle
    final ch = size.height * 0.28;
    final candle = Rect.fromLTWH(cx - 14, base - size.height * 0.11 - ch, 28, ch);
    canvas.drawRRect(RRect.fromRectAndRadius(candle, const Radius.circular(8)), Paint()..color = KK.sage);
    // wick
    final top = Offset(cx, candle.top);
    canvas.drawLine(top, top.translate(0, -12), Paint()..color = KK.bark..strokeWidth = 3);
    if (out) {
      final smoke = Paint()
        ..color = KK.bark.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      final path = Path()..moveTo(cx, top.dy - 14);
      for (var i = 1; i <= 4; i++) {
        path.quadraticBezierTo(cx + (i.isOdd ? 18 : -18), top.dy - 14 - i * 18 + 9, cx, top.dy - 14 - i * 18);
      }
      canvas.drawPath(path, smoke);
      return;
    }
    // flame bends and shrinks while blowing
    final h = 70 * (1 - 0.6 * progress);
    final lean = 30 * flicker;
    final flame = Path()
      ..moveTo(cx, top.dy - 10)
      ..quadraticBezierTo(cx - 26, top.dy - 10 - h * 0.4, cx + lean, top.dy - 10 - h)
      ..quadraticBezierTo(cx + 26, top.dy - 10 - h * 0.4, cx, top.dy - 10);
    canvas.drawPath(flame, Paint()..color = const Color(0xFFF2B35B).withValues(alpha: 0.85));
    canvas.drawCircle(Offset(cx + lean * 0.3, top.dy - 10 - h * 0.3), math.max(6, 12 * (1 - progress)),
        Paint()..color = const Color(0xFFFFE3A3));
  }

  @override
  bool shouldRepaint(_CandlePainter old) =>
      old.flicker != flicker || old.out != out || old.progress != progress;
}
