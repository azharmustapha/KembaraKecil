import 'package:flutter_test/flutter_test.dart';
import 'package:kembarakecil/app.dart';
import 'package:kembarakecil/core/services/app_state.dart';
import 'package:kembarakecil/core/services/audio_service.dart';
import 'package:kembarakecil/core/utils/parent_gate_logic.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Future<void> pumpApp(WidgetTester tester, AppState state) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(KembaraApp(state: state));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first run asks for a nickname and birth month, then shows home', (tester) async {
    final state = await makeState(withChild: false);
    await pumpApp(tester, state);
    expect(find.text('Siapa yang bermain?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('save-profile')));
    await tester.pump();
    expect(find.text('Sila isi nama panggilan.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('nickname')), 'Danial');
    await tester.tap(find.byKey(const Key('save-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Hai, Danial!'), findsOneWidget);
    expect(state.storage.profiles.single.nickname, 'Danial');
  });

  testWidgets('one tap switches BM and EN and is saved', (tester) async {
    final state = await makeState();
    await pumpApp(tester, state);
    expect(find.text('Hai, Aisyah!'), findsOneWidget);
    expect(find.text('Tiup Lilin Hari Jadi'), findsOneWidget);

    await tester.tap(find.byKey(const Key('lang-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Hi, Aisyah!'), findsOneWidget);
    expect(find.text('Blow the Birthday Candle'), findsOneWidget);
    expect(state.storage.language, 'en');
    expect((state.audio as SilentAudioService).lang, 'en');
  });

  testWidgets('a child under 2 sees the baby note', (tester) async {
    final state = await makeState(birthYear: 2025);
    await pumpApp(tester, state);
    expect(find.byKey(const Key('baby-note')), findsOneWidget);
  });

  testWidgets('parent zone needs the right maths answer', (tester) async {
    final state = await makeState();
    await pumpApp(tester, state);
    await tester.tap(find.byKey(const Key('parent-zone')));
    await tester.pumpAndSettle();
    expect(find.text('Untuk ibu bapa'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('gate-answer')), '999');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Belum tepat. Ini soalan baharu.'), findsOneWidget);
    expect(find.text('Zon ibu bapa'), findsNothing);

    final q = tester.widget<Text>(find.byKey(const Key('gate-question'))).data!;
    final answer = _solve(q);
    await tester.enterText(find.byKey(const Key('gate-answer')), '$answer');
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Zon ibu bapa'), findsOneWidget);
    expect(find.textContaining('RM14.90'), findsOneWidget);
  });

  testWidgets('premium tiles show a gentle lock, not the activity', (tester) async {
    final state = await makeState();
    await pumpApp(tester, state);
    await tester.ensureVisible(find.byKey(const Key('tile-bot-nelayan')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tile-bot-nelayan')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Family Pass'), findsWidgets);
    expect(find.textContaining('akan datang'), findsOneWidget);
  });
}

int _solve(String q) {
  const ms = [
    'kosong', 'satu', 'dua', 'tiga', 'empat', 'lima', 'enam', 'tujuh', 'lapan', 'sembilan', 'sepuluh',
    'sebelas', 'dua belas', 'tiga belas', 'empat belas', 'lima belas', 'enam belas', 'tujuh belas',
    'lapan belas', 'sembilan belas',
  ];
  for (var a = 0; a < 20; a++) {
    for (var b = 0; b < 20; b++) {
      for (final add in [true, false]) {
        final m = MathQuestion(a, b, add);
        if (m.text('ms') == q) return m.answer;
      }
    }
  }
  throw StateError('unknown question $q $ms');
}
