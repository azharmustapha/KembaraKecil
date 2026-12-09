import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../constants/theme.dart';
import '../i18n/voice.dart';
import '../models/activities.dart';
import '../services/app_state.dart';

/// Picks praise lines. Tests can replace it for a fixed order.
math.Random celebrationRandom = math.Random();

/// A short burst of falling confetti (3 seconds, then it stops).
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key, this.pieces = 90, this.duration = const Duration(milliseconds: 3200)});
  final int pieces;
  final Duration duration;
  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration)..forward();
  late final List<_Piece> _pieces = List.generate(widget.pieces, (i) => _Piece(math.Random(i * 7919 + 13)));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) => CustomPaint(
            key: const Key('confetti'),
            painter: _ConfettiPainter(_pieces, _c.value),
            child: const SizedBox.expand(),
          ),
        ),
      );
}

class _Piece {
  _Piece(math.Random r)
      : x = r.nextDouble(),
        vx = (r.nextDouble() - 0.5) * 0.5,
        vy = 0.25 + r.nextDouble() * 0.6,
        spin = (r.nextDouble() - 0.5) * 18,
        size = 7 + r.nextDouble() * 8,
        round = r.nextBool(),
        color = _colors[r.nextInt(_colors.length)];
  final double x, vx, vy, spin, size;
  final bool round;
  final Color color;
  static const _colors = [
    Color(0xFFEE7F5B), Color(0xFFF6C453), Color(0xFF7CC3A0), Color(0xFF7FA7E8), Color(0xFFC59BE8), Color(0xFFF49AB4),
  ];
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.t);
  final List<_Piece> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final fade = t < 0.75 ? 1.0 : (1 - (t - 0.75) / 0.25);
    for (final p in pieces) {
      // Thrown up from the top, then falls with gravity.
      final y = -0.1 + p.vy * t * 1.6 + 0.9 * t * t - 0.35 * t;
      final x = p.x + p.vx * t;
      final paint = Paint()..color = p.color.withValues(alpha: fade.clamp(0, 1));
      canvas.save();
      canvas.translate(x * size.width, y * size.height);
      canvas.rotate(p.spin * t);
      if (p.round) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.5), const Radius.circular(2)),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

/// Full-screen "Tahniah!" with confetti. Returns true for "play again" (or
/// "next level"), false for "back to dashboard".
Future<bool> showCelebration(
  BuildContext context, {
  required String headline,
  String? sub,
  Token? token,
  Token? milestone,
  bool finalRound = true,
}) async {
  final r = await Navigator.of(context).push<bool>(PageRouteBuilder<bool>(
    opaque: false,
    barrierDismissible: false,
    transitionDuration: const Duration(milliseconds: 250),
    pageBuilder: (_, _, _) => _CelebrationPage(
      headline: headline,
      sub: sub,
      token: token,
      milestone: milestone,
      finalRound: finalRound,
    ),
    transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
  ));
  return r ?? false;
}

class _CelebrationPage extends StatefulWidget {
  const _CelebrationPage({required this.headline, this.sub, this.token, this.milestone, required this.finalRound});
  final String headline;
  final String? sub;
  final Token? token;
  final Token? milestone;
  final bool finalRound;
  @override
  State<_CelebrationPage> createState() => _CelebrationPageState();
}

class _CelebrationPageState extends State<_CelebrationPage> with SingleTickerProviderStateMixin {
  late final AnimationController _pop =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..forward();

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  Widget _tokenCard(BuildContext context, Token t, String label) {
    final lang = AppScope.of(context).lang;
    return ScaleTransition(
      scale: CurvedAnimation(parent: _pop, curve: Curves.elasticOut),
      child: Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4D6),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: KK.goldLeaf, width: 3),
        ),
        child: Column(children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w800, color: KK.terracotta)),
          Text(t.emoji, style: const TextStyle(fontSize: 64)),
          Text(t.name.of(lang),
              key: const Key('celebration-token'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.35),
      body: Stack(children: [
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: KK.sand, borderRadius: BorderRadius.circular(36)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('🎉', style: TextStyle(fontSize: 56)),
                Text(widget.headline,
                    key: const Key('celebration-headline'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 38, color: KK.terracotta)),
                if (widget.sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(widget.sub!, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
                  ),
                if (widget.token != null) _tokenCard(context, widget.token!, s.newToken),
                if (widget.milestone != null) _tokenCard(context, widget.milestone!, s.milestonesTitle),
                const SizedBox(height: 24),
                if (widget.finalRound) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 64,
                    child: FilledButton.icon(
                      key: const Key('celebrate-again'),
                      style: FilledButton.styleFrom(backgroundColor: KK.terracotta),
                      onPressed: () => Navigator.of(context).pop(true),
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(s.again),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton.icon(
                      key: const Key('celebrate-home'),
                      onPressed: () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.home_rounded),
                      label: Text(s.toDashboard, style: const TextStyle(fontSize: 18)),
                    ),
                  ),
                ] else
                  SizedBox(
                    width: double.infinity,
                    height: 64,
                    child: FilledButton.icon(
                      key: const Key('celebrate-next'),
                      style: FilledButton.styleFrom(backgroundColor: KK.terracotta),
                      onPressed: () => Navigator.of(context).pop(true),
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(s.next),
                    ),
                  ),
              ]),
            ),
          ),
        ),
        const ConfettiBurst(),
      ]),
    );
  }
}

/// Between levels of a set: short praise and "next".
Future<void> celebrateLevel(BuildContext context, {required int nextLevel, required int levels}) async {
  final app = AppScope.of(context);
  final praise = V.praise[celebrationRandom.nextInt(V.praise.length)];
  app.audio.playOnce('assets/audio/ambient/chime.wav');
  app.audio.say(V.levelUp[(nextLevel - 2) % V.levelUp.length].of(app.lang));
  await showCelebration(context,
      headline: praise.of(app.lang), sub: app.s.level(nextLevel, levels), finalRound: false);
}

/// End of a whole set: award the token, confetti, praise. Calls [onAgain] if
/// the child wants to play again; otherwise returns to the dashboard.
Future<void> completeActivity(BuildContext context, Activity a, {VoidCallback? onAgain}) async {
  final app = AppScope.of(context);
  final nav = Navigator.of(context);
  final milestone = await app.awardToken(a);
  final praise = V.praise[celebrationRandom.nextInt(V.praise.length)];
  app.audio.playOnce('assets/audio/ambient/chime.wav');
  () async {
    await app.audio.say(praise.of(app.lang));
    await app.audio.say(V.gotToken(milestone?.token ?? a.token).of(app.lang));
  }();
  if (!context.mounted) return;
  final again = await showCelebration(context,
      headline: praise.of(app.lang), token: a.token, milestone: milestone?.token);
  if (again) {
    onAgain?.call();
  } else {
    nav.maybePop();
  }
}
