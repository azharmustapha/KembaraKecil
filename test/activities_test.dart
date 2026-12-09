import 'package:flutter_test/flutter_test.dart';
import 'package:kembarakecil/core/models/activities.dart';
import 'package:kembarakecil/core/services/app_state.dart';
import 'package:kembarakecil/core/widgets/guided_activity.dart';
import 'package:kembarakecil/core/widgets/screen_sleep.dart';
import 'package:kembarakecil/features/calm_mode/rain_activity.dart';
import 'package:kembarakecil/features/oral_motor/candle_activity.dart';
import 'package:kembarakecil/features/oral_motor/owl_activity.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Activity byId(String id) => activities.firstWhere((a) => a.id == id);

Future<void> pumpScreen(WidgetTester tester, AppState state, Widget screen) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(AppScope(state: state, child: MaterialApp(home: screen)));
  await tester.pump();
}

double overlayOpacity(WidgetTester tester) =>
    tester.widget<AnimatedOpacity>(find.byKey(const Key('screen-sleep-overlay'))).opacity;

void main() {
  testWidgets('scavenger hunt: Dah Jumpa advances, screen sleeps after 10 s and wakes on touch', (tester) async {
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

    // Timed steps run to the end on their own.
    for (var i = 0; i < 45; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Selesai'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('candle: calibrates, ignores quiet room, goes out on a strong puff', (tester) async {
    final mic = FakeMic();
    final state = await makeState(mic: mic);
    await pumpScreen(tester, state, CandleActivity(activity: byId('tiup-lilin')));
    await tester.tap(find.text('Benarkan mikrofon'));
    await tester.pump();
    expect(find.text('Shh… mendengar bunyi bilik'), findsOneWidget);

    // The detector uses a real stopwatch, so feed samples with real waits.
    await tester.runAsync(() async {
      for (var i = 0; i < 24; i++) {
        mic.controller.add(-50);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pump();
    expect(find.text('Tiup!'), findsOneWidget);

    await tester.runAsync(() async {
      for (var i = 0; i < 14; i++) {
        mic.controller.add(-10);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pump();
    expect(find.text('Hebat!'), findsOneWidget);
    expect(find.text('Main lagi'), findsOneWidget);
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

  testWidgets('rain stops by itself after the set time', (tester) async {
    final state = await makeState();
    await pumpScreen(tester, state, RainActivity(activity: byId('hujan-atap-zink'), length: const Duration(seconds: 5)));
    await tester.tap(find.text('Mula'));
    await tester.pump();
    expect(find.byKey(const Key('rain-left')), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Hujan sudah berhenti. Selamat tidur.'), findsOneWidget);
  });
}
