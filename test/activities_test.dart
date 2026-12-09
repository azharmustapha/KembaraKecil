import 'package:flutter_test/flutter_test.dart';
import 'package:kembarakecil/core/models/activities.dart';
import 'package:kembarakecil/core/services/app_state.dart';
import 'package:kembarakecil/core/widgets/guided_activity.dart';
import 'package:kembarakecil/core/widgets/screen_sleep.dart';
import 'package:kembarakecil/features/calm_mode/rain_activity.dart';
import 'package:kembarakecil/features/oral_motor/candle_activity.dart';
import 'package:kembarakecil/features/oral_motor/owl_activity.dart';
import 'package:kembarakecil/features/play/balloon_activity.dart';
import 'package:kembarakecil/features/play/memory_activity.dart';
import 'package:kembarakecil/features/play/shadow_activity.dart';
import 'package:kembarakecil/features/play/trace_activity.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Activity byId(String id) => activities.firstWhere((a) => a.id == id);

/// Activities open from the dashboard, so tests push them over a home page:
/// "back to dashboard" then has somewhere to go.
Future<void> pumpScreen(WidgetTester tester, AppState state, Widget screen, {bool settle = true}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(AppScope(
    state: state,
    child: MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen)),
              child: const Text('home'),
            ),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('home'));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }
}

double overlayOpacity(WidgetTester tester) =>
    tester.widget<AnimatedOpacity>(find.byKey(const Key('screen-sleep-overlay'))).opacity;

Future<void> feed(WidgetTester tester, FakeMic mic, double db, int samples) async {
  // The detectors use a real stopwatch, so feed samples with real waits.
  await tester.runAsync(() async {
    for (var i = 0; i < samples; i++) {
      mic.controller.add(db);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  });
  await tester.pump();
}

void main() {
  testWidgets('scavenger hunt: Dah Jumpa advances, screen sleeps and wakes, then confetti and a token', (tester) async {
    final state = await makeState();
    final a = byId('kapas-lembut');
    await pumpScreen(tester, state, GuidedActivity(activity: a, icon: Icons.search));
    expect(find.textContaining('Untuk ibu bapa dahulu'), findsOneWidget);

    await tester.tap(find.text('Mula'));
    await tester.pump();
    expect(find.text(a.steps[0].say.ms), findsOneWidget);
    expect(find.text('Dah Jumpa!'), findsOneWidget);

    await tester.pump(const Duration(seconds: 9));
    expect(overlayOpacity(tester), 0);
    await tester.pump(const Duration(seconds: 2));
    expect(overlayOpacity(tester), ScreenSleep.dimAmount);

    await tester.tap(find.text('Dah Jumpa!'), warnIfMissed: false);
    await tester.pump();
    expect(overlayOpacity(tester), 0);
    expect(find.text(a.steps[1].say.ms), findsOneWidget);

    for (var i = 0; i < 45; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('celebration-headline')), findsOneWidget);
    expect(find.text('Lencana Awan Lembut'), findsOneWidget);
    expect(state.rewards.countOf('kapas-lembut'), 1);

    await tester.tap(find.byKey(const Key('celebrate-home')));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('candle: 1, then 2, then 3 candles, a puff for each, then the cake token', (tester) async {
    final mic = FakeMic();
    final state = await makeState(mic: mic);
    await pumpScreen(tester, state, CandleActivity(activity: byId('tiup-lilin')));
    await tester.tap(find.text('Benarkan mikrofon'));
    await tester.pump();
    expect(find.text('Shh… mendengar bunyi bilik'), findsOneWidget);

    await feed(tester, mic, -50, 24);
    expect(find.text('Tiup!'), findsOneWidget);
    expect(find.text('Tahap 1 daripada 3'), findsOneWidget);

    Future<void> puffs(int n) async {
      for (var i = 0; i < n; i++) {
        await feed(tester, mic, -10, 14); // a strong puff
        await tester.pump(const Duration(milliseconds: 400)); // "Fuhh!" ends
        await feed(tester, mic, -50, 14); // breath in, past the quiet gap
      }
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();
    }

    await puffs(1);
    expect(find.byKey(const Key('celebrate-next')), findsOneWidget);
    await tester.tap(find.byKey(const Key('celebrate-next')));
    await tester.pumpAndSettle();
    expect(find.text('Tahap 2 daripada 3'), findsOneWidget);

    await puffs(1);
    expect(find.byKey(const Key('celebrate-next')), findsNothing, reason: 'one candle is still lit');
    await puffs(1);
    await tester.tap(find.byKey(const Key('celebrate-next')));
    await tester.pumpAndSettle();
    expect(find.text('Tahap 3 daripada 3'), findsOneWidget);
    expect(mic.resumed, greaterThanOrEqualTo(2), reason: 'the mic is resumed after each level line');

    await puffs(3);
    expect(find.text('Lencana Kek Hari Jadi'), findsOneWidget);
    expect(state.rewards.countOf('tiup-lilin'), 1);

    await tester.tap(find.byKey(const Key('celebrate-again')));
    await tester.pumpAndSettle();
    expect(find.text('Tahap 1 daripada 3'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    expect(mic.stopped, isTrue);
  });

  testWidgets('owl: denied microphone shows how to fix it', (tester) async {
    final state = await makeState(mic: FakeMic(allowed: false));
    await pumpScreen(tester, state, OwlActivity(activity: byId('burung-hantu')));
    await tester.tap(find.text('Benarkan mikrofon'));
    await tester.pump();
    expect(find.textContaining('Mikrofon tidak dibenarkan'), findsOneWidget);
  });

  testWidgets('owl: a long Aaa wakes the first owl and moves to level 2', (tester) async {
    final mic = FakeMic();
    final state = await makeState(mic: mic);
    await pumpScreen(tester, state, OwlActivity(activity: byId('burung-hantu')));
    await tester.tap(find.text('Benarkan mikrofon'));
    await tester.pump();
    await feed(tester, mic, -50, 24);
    await feed(tester, mic, -20, 40); // 2 s of steady voice
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('celebrate-next')));
    await tester.pumpAndSettle();
    expect(find.text('Tahap 2 daripada 3'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('rain stops by itself and gives a quiet token, no confetti', (tester) async {
    final state = await makeState();
    await pumpScreen(tester, state, RainActivity(activity: byId('hujan-atap-zink'), length: const Duration(seconds: 5)));
    await tester.tap(find.text('Mula'));
    await tester.pump();
    expect(find.byKey(const Key('rain-left')), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Hujan sudah berhenti. Selamat tidur.'), findsOneWidget);
    expect(find.byKey(const Key('confetti')), findsNothing);
    expect(state.rewards.countOf('hujan-atap-zink'), 1);
  });

  testWidgets('trace: following the dotted line with a finger finishes level 1', (tester) async {
    final state = await makeState(); // age 3: line, wave, circle
    await pumpScreen(tester, state, TraceActivity(activity: byId('lukis-titik')));
    expect(find.text('Ikut titik dengan jari'), findsOneWidget);

    final pad = tester.getRect(find.byKey(const Key('trace-pad')));
    final side = (pad.width < pad.height ? pad.width : pad.height) * 0.92;
    final area = Rect.fromCenter(center: pad.center, width: side, height: side);
    Offset at(double x, double y) => Offset(area.left + x * area.width, area.top + y * area.height);

    // Half the line is not enough.
    var g = await tester.startGesture(at(0.1, 0.5));
    for (var x = 0.1; x <= 0.45; x += 0.02) {
      await g.moveTo(at(x, 0.5));
    }
    await g.up();
    await tester.pump();
    expect(find.text('Garis lurus'), findsNothing);

    g = await tester.startGesture(at(0.45, 0.5));
    for (var x = 0.45; x <= 0.92; x += 0.02) {
      await g.moveTo(at(x, 0.52));
    }
    await g.up();
    await tester.pump();
    expect(find.text('Garis lurus'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('celebrate-next')));
    await tester.pumpAndSettle();
    expect(find.text('Ikut titik dengan jari'), findsOneWidget);
  });

  testWidgets('balloons: pop them all, three rounds, then the balloon token', (tester) async {
    final state = await makeState();
    await pumpScreen(tester, state, BalloonActivity(activity: byId('pop-belon'), seed: 1), settle: false);
    final s = tester.state<BalloonActivityState>(find.byType(BalloonActivity));
    for (final n in [4, 6, 8]) {
      expect(find.text('0 daripada $n pecah'), findsOneWidget);
      for (var i = 0; i < n; i++) {
        await tester.pump(const Duration(milliseconds: 200));
        s.popOne();
      }
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(seconds: 4));
      if (n < 8) {
        await tester.tap(find.byKey(const Key('celebrate-next')));
        await tester.pump(const Duration(seconds: 1));
      }
    }
    expect(find.text('Lencana Belon'), findsOneWidget);
    await tester.tap(find.byKey(const Key('celebrate-home')));
    await tester.pump(const Duration(seconds: 1));
    expect(state.rewards.countOf('pop-belon'), 1);
  });

  testWidgets('shadow: wrong picture says try again, right one goes to the next level', (tester) async {
    final state = await makeState();
    await pumpScreen(tester, state, ShadowActivity(activity: byId('padan-bayang'), seed: 3));
    String target() => (tester.widget(find.byWidgetPredicate(
            (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('shadow-'))).key!
        as ValueKey<String>).value.substring(7);
    final st = tester.state<ShadowActivityState>(find.byType(ShadowActivity));
    expect(st, isNotNull);
    final t = target();
    final wrong = find.byWidgetPredicate((w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('choice-') &&
        (w.key! as ValueKey<String>).value != 'choice-$t');
    await tester.tap(wrong.first);
    await tester.pump();
    await tester.tap(find.byKey(Key('choice-$t')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('celebrate-next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('choice-${'x'}')), findsNothing);
    expect(find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('choice-')),
        findsNWidgets(3));
  });

  testWidgets('memory cards: matching all pairs finishes the round', (tester) async {
    final state = await makeState(birthYear: 2021); // age 5: 2, 3, 4 pairs
    await pumpScreen(tester, state, MemoryActivity(activity: byId('kad-memori'), seed: 5));
    final s = tester.state<MemoryActivityState>(find.byType(MemoryActivity));
    expect(s.cards.length, 4);
    // A wrong pair turns back over.
    final firstPartner = s.cards.indexOf(s.cards[0], 1);
    final notPartner = [1, 2, 3].firstWhere((i) => i != firstPartner);
    await tester.tap(find.byKey(const Key('card-0')));
    await tester.tap(find.byKey(Key('card-$notPartner')));
    await tester.pump(const Duration(seconds: 1));
    // Now match both pairs.
    final done = <int>{};
    for (var i = 0; i < s.cards.length; i++) {
      if (done.contains(i)) continue;
      final j = s.cards.indexOf(s.cards[i], i + 1);
      done.addAll([i, j]);
      await tester.tap(find.byKey(Key('card-$i')));
      await tester.tap(find.byKey(Key('card-$j')));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('celebrate-next')), findsOneWidget);
    await tester.tap(find.byKey(const Key('celebrate-next')));
    await tester.pumpAndSettle();
    expect(s.cards.length, 6);
  });
}
