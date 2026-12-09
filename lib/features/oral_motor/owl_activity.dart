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

/// Burung Hantu "Aaaaa": three rounds with 1, 2, then 3 sleepy owls. A
/// steady "Aaa" for 1.5 s wakes one owl.
class OwlActivity extends StatefulWidget {
  const OwlActivity({super.key, required this.activity});
  final Activity activity;
  @override
  State<OwlActivity> createState() => _OwlActivityState();
}

class _OwlActivityState extends State<OwlActivity> with MicGame {
  SustainedVoiceDetector? _detector;
  bool _spoke = false;
  int _level = 1;
  int _awake = 0;
  Duration _quietUntil = Duration.zero;

  int get _levels => widget.activity.levels;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_spoke) {
      _spoke = true;
      final app = AppScope.of(context);
      app.audio.say(V.owlIntro.of(app.lang));
    }
  }

  @override
  void onCalibrated(double floor) => _detector = SustainedVoiceDetector(floorDb: floor);

  @override
  void onLevel(double dbfs, Duration at) {
    if (at < _quietUntil) return;
    final woke = _detector!.add(dbfs, at);
    setState(() {});
    if (!woke) return;
    _detector!.reset();
    _quietUntil = at + const Duration(milliseconds: 700);
    final app = AppScope.of(context);
    setState(() => _awake++);
    if (_awake < _level) {
      sayMuted(V.owlAwake.of(app.lang));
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
        _awake = 0;
        phase = MicPhase.playing;
      });
      _detector?.reset();
      sayMuted((_level == 2 ? V.owl2 : V.owl3).of(app.lang));
    } else {
      await completeActivity(context, widget.activity, onAgain: _restart);
    }
  }

  void _restart() {
    _detector?.reset();
    final app = AppScope.of(context);
    setState(() {
      _level = 1;
      _awake = 0;
      phase = MicPhase.playing;
    });
    sayMuted(V.owlIntro.of(app.lang));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    final progress = phase == MicPhase.won ? 1.0 : (_detector?.progress ?? 0);
    return ActivityFrame(
      activity: widget.activity,
      child: Column(
        children: [
          LevelDots(level: _level, levels: _levels),
          Text(s.level(_level, _levels), key: const Key('level-label')),
          Expanded(
            child: CustomPaint(
              key: const Key('owl'),
              painter: _OwlPainter(
                opens: [for (var i = 0; i < _level; i++) i < _awake ? 1.0 : (i == _awake ? progress : 0.0)],
              ),
              child: const SizedBox.expand(),
            ),
          ),
          if (phase == MicPhase.playing) ...[
            Text(s.sayAaa, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: progress, minHeight: 14, color: KK.sageDark, backgroundColor: KK.sandDark),
            ),
          ],
          if (phase == MicPhase.won) Text(s.welldone, style: Theme.of(context).textTheme.headlineMedium),
          MicStatus(phase: phase, onAllow: startMic),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _OwlPainter extends CustomPainter {
  _OwlPainter({required this.opens});
  final List<double> opens;

  @override
  void paint(Canvas canvas, Size size) {
    final n = opens.length;
    final r = math.min(size.shortestSide * 0.32, size.width / (n * 2.2));
    final y = size.height * 0.55;
    // branch
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(size.width / 2, y + r * 1.05), width: size.width * 0.95, height: 18), const Radius.circular(9)),
      Paint()..color = const Color(0xFF8A6E55),
    );
    for (var i = 0; i < n; i++) {
      _owl(canvas, Offset(size.width * (i + 0.5) / n, y), r, opens[i]);
    }
  }

  void _owl(Canvas canvas, Offset c, double r, double open) {
    // body and ears
    final body = Paint()..color = const Color(0xFFB08D6E);
    canvas.drawOval(Rect.fromCenter(center: c, width: r * 1.7, height: r * 2.0), body);
    for (final sx in [-1.0, 1.0]) {
      final ear = Path()
        ..moveTo(c.dx + sx * r * 0.35, c.dy - r * 0.85)
        ..lineTo(c.dx + sx * r * 0.7, c.dy - r * 1.25)
        ..lineTo(c.dx + sx * r * 0.75, c.dy - r * 0.6)
        ..close();
      canvas.drawPath(ear, body);
    }
    canvas.drawOval(Rect.fromCenter(center: c.translate(0, r * 0.35), width: r * 1.0, height: r * 1.0),
        Paint()..color = const Color(0xFFE6D5B8));
    // eyes: lids lift as progress grows
    for (final sx in [-1.0, 1.0]) {
      final e = c.translate(sx * r * 0.38, -r * 0.3);
      final er = r * 0.3;
      canvas.drawCircle(e, er, Paint()..color = Colors.white);
      canvas.drawCircle(e, er * 0.45, Paint()..color = KK.bark);
      final lid = Rect.fromLTRB(e.dx - er - 2, e.dy - er - 2, e.dx + er + 2, e.dy - er - 2 + (2 * er + 4) * (1 - open));
      canvas.save();
      canvas.clipPath(Path()..addOval(Rect.fromCircle(center: e, radius: er + 1)));
      canvas.drawRect(lid, Paint()..color = const Color(0xFF9C7A5D));
      canvas.restore();
    }
    // beak
    final beak = Path()
      ..moveTo(c.dx - r * 0.1, c.dy - r * 0.05)
      ..lineTo(c.dx + r * 0.1, c.dy - r * 0.05)
      ..lineTo(c.dx, c.dy + r * 0.15)
      ..close();
    canvas.drawPath(beak, Paint()..color = KK.terracotta);
  }

  @override
  bool shouldRepaint(_OwlPainter old) => old.opens.toString() != opens.toString();
}
