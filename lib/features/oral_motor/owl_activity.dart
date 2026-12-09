import 'package:material_ui/material_ui.dart';

import '../../core/constants/theme.dart';
import '../../core/models/activities.dart';
import '../../core/services/app_state.dart';
import '../../core/utils/level_detectors.dart';
import '../../core/widgets/activity_frame.dart';
import 'mic_game.dart';

/// Burung Hantu "Aaaaa": a steady "Aaa" for 1.5 s opens the sleepy owl's eyes.
class OwlActivity extends StatefulWidget {
  const OwlActivity({super.key, required this.activity});
  final Activity activity;
  @override
  State<OwlActivity> createState() => _OwlActivityState();
}

class _OwlActivityState extends State<OwlActivity> with MicGame {
  SustainedVoiceDetector? _detector;
  bool _spoke = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_spoke) {
      _spoke = true;
      final app = AppScope.of(context);
      app.audio.say(app.lang == 'en'
          ? 'The owl is sleepy. Wake it up with a long Aaaaa!'
          : 'Burung hantu mengantuk. Kejutkan dia dengan bunyi Aaaaa yang panjang!');
    }
  }

  @override
  void onCalibrated(double floor) => _detector = SustainedVoiceDetector(floorDb: floor);

  @override
  void onLevel(double dbfs, Duration at) {
    final won = _detector!.add(dbfs, at);
    setState(() {});
    if (won) {
      setState(() => phase = MicPhase.won);
      final app = AppScope.of(context);
      app.audio.playOnce('assets/audio/ambient/chime.wav');
      app.audio.say(app.lang == 'en' ? 'Hoo hoo! The owl is awake. Well done!' : 'Hu hu! Burung hantu sudah bangun. Hebat!');
    }
  }

  void _again() {
    _detector?.reset();
    setState(() => phase = MicPhase.playing);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    final open = phase == MicPhase.won ? 1.0 : (_detector?.progress ?? 0);
    return ActivityFrame(
      activity: widget.activity,
      bottom: phase == MicPhase.won
          ? BigBottomButton(label: s.again, icon: Icons.refresh_rounded, onPressed: _again)
          : null,
      child: Column(
        children: [
          Expanded(
            child: CustomPaint(
              key: const Key('owl'),
              painter: _OwlPainter(open: open),
              child: const SizedBox.expand(),
            ),
          ),
          if (phase == MicPhase.playing) ...[
            Text(s.sayAaa, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: open, minHeight: 14, color: KK.sageDark, backgroundColor: KK.sandDark),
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
  _OwlPainter({required this.open});
  final double open;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.55);
    final r = size.shortestSide * 0.32;
    // branch
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: c.translate(0, r * 1.05), width: size.width * 0.9, height: 18), const Radius.circular(9)),
      Paint()..color = const Color(0xFF8A6E55),
    );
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
      ..moveTo(c.dx - 10, c.dy - r * 0.05)
      ..lineTo(c.dx + 10, c.dy - r * 0.05)
      ..lineTo(c.dx, c.dy + r * 0.15)
      ..close();
    canvas.drawPath(beak, Paint()..color = KK.terracotta);
  }

  @override
  bool shouldRepaint(_OwlPainter old) => old.open != open;
}
