import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/theme.dart';
import '../../core/i18n/voice.dart';
import '../../core/services/app_state.dart';

/// Beta 1 sign-in: a playful welcome with one big button. There are no
/// accounts or passwords yet (owner decision, 9 Dec 2026).
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _float =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  void _go() {
    final app = AppScope.of(context);
    app.audio.say(V.welcome.of(app.lang));
    app.signIn();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    // Friends stay at the top and bottom edges, away from the title.
    const friends = [
      ('🐘', 0.08, 0.06), ('🦋', 0.42, 0.13), ('☀️', 0.78, 0.07), ('🌈', 0.05, 0.22),
      ('🐢', 0.8, 0.24), ('🐥', 0.1, 0.7), ('🌼', 0.78, 0.68), ('🐸', 0.45, 0.74),
    ];
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFBFE3F5), Color(0xFFFFF2D9), Color(0xFFD7EFC9)],
          ),
        ),
        child: SafeArea(
          child: Stack(children: [
            // Friends drifting slowly around the title.
            AnimatedBuilder(
              animation: _float,
              builder: (context, _) => LayoutBuilder(
                builder: (context, box) => Stack(children: [
                  for (final (i, (e, x, y)) in friends.indexed)
                    Positioned(
                      left: box.maxWidth * x,
                      top: box.maxHeight * y + 12 * math.sin(_float.value * math.pi * 2 + i),
                      child: Text(e, style: TextStyle(fontSize: 32 + (i % 3) * 8.0)),
                    ),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 12, 28, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(14)),
                      child: Text(s.betaLabel, style: const TextStyle(fontWeight: FontWeight.w800, color: KK.terracotta)),
                    ),
                  ),
                  const Spacer(flex: 3),
                  ScaleTransition(
                    scale: Tween(begin: 0.95, end: 1.05).animate(CurvedAnimation(parent: _float, curve: Curves.easeInOut)),
                    child: Container(
                      width: 150,
                      height: 150,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: KK.terracotta.withValues(alpha: 0.25), blurRadius: 30, spreadRadius: 4)],
                      ),
                      child: const Text('🧭', style: TextStyle(fontSize: 84)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(s.welcomeTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: KK.bark, height: 1.1)),
                  const SizedBox(height: 8),
                  Text(s.welcomeSub, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
                  const Spacer(flex: 4),
                  SizedBox(
                    height: 76,
                    child: FilledButton(
                      key: const Key('sign-in'),
                      onPressed: _go,
                      style: FilledButton.styleFrom(
                        backgroundColor: KK.terracotta,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(38)),
                        elevation: 4,
                      ),
                      child: Text(s.signIn, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(s.signInNote, textAlign: TextAlign.center),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
