import 'package:flutter_test/flutter_test.dart';
import 'package:kembarakecil/app.dart';
import 'package:kembarakecil/core/models/activities.dart';
import 'package:kembarakecil/core/services/app_state.dart';
import 'package:kembarakecil/core/utils/parent_gate_logic.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Future<void> pumpApp(WidgetTester tester, AppState state, {bool settle = true}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(KembaraApp(state: state));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Activity byId(String id) => activities.firstWhere((a) => a.id == id);

void main() {
  testWidgets('welcome, sign in without a password, add a child, pick them, see their dashboard', (tester) async {
    final state = await makeState(withChild: false);
    await pumpApp(tester, state, settle: false);
    expect(find.text('Jom Masuk!'), findsOneWidget);

    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pumpAndSettle();
    expect(find.text('Siapa nak main hari ini?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('save-profile')));
    await tester.pump();
    expect(find.text('Sila isi nama panggilan.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('avatar-1')));
    await tester.enterText(find.byKey(const Key('nickname')), 'Danial');
    await tester.tap(find.byKey(const Key('save-profile')));
    await tester.pumpAndSettle();
    final p = state.storage.profiles.single;
    expect(p.nickname, 'Danial');
    expect(p.avatarEmoji, '🐯');

    await tester.tap(find.byKey(Key('child-${p.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Hai, Danial!'), findsOneWidget);

    // Back to "who is playing", then sign out to the welcome screen.
    await tester.tap(find.byKey(const Key('switch-child')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sign-out')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Jom Masuk!'), findsOneWidget);
  });

  testWidgets('a 3-year-old sees only 2–3 activities in the Little Garden', (tester) async {
    final state = await makeState(birthYear: 2023);
    await pumpApp(tester, state);
    expect(find.text('Taman Si Comel'), findsOneWidget);
    expect(find.byKey(const Key('tile-tiup-lilin')), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('tile-pop-belon')), 300, scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('tile-pop-belon')), findsOneWidget);
    expect(find.byKey(const Key('tile-kad-memori')), findsNothing);
    expect(find.byKey(const Key('tile-cari-bentuk')), findsNothing);
  });

  testWidgets('a 6-year-old gets the space dashboard with memory cards and no balloons', (tester) async {
    final state = await makeState(birthYear: 2020);
    await pumpApp(tester, state);
    expect(find.text('Angkasa Pengembara'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('tile-kad-memori')), 300, scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('tile-kad-memori')), findsOneWidget);
    expect(find.byKey(const Key('tile-pop-belon')), findsNothing);
  });

  testWidgets('a child under 2 sees the baby note and only gentle activities', (tester) async {
    final state = await makeState(birthYear: 2025);
    await pumpApp(tester, state);
    expect(find.byKey(const Key('baby-note')), findsOneWidget);
    expect(find.byKey(const Key('tile-tiup-lilin')), findsNothing);
    await tester.scrollUntilVisible(find.byKey(const Key('tile-hujan-atap-zink')), 300, scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('tile-hujan-atap-zink')), findsOneWidget);
  });

  testWidgets('tokens show on the dashboard and in the collection', (tester) async {
    final state = await makeState();
    await state.awardToken(byId('tiup-lilin'));
    await state.awardToken(byId('tiup-lilin'));
    await state.awardToken(byId('lompat-katak'));
    await pumpApp(tester, state);
    expect(find.text('🏅 3 lencana'), findsOneWidget);
    expect(find.text('×2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('see-tokens')));
    await tester.pumpAndSettle();
    expect(find.text('Lencana Kek Hari Jadi'), findsOneWidget);
    expect(find.text('Bintang Kecil'), findsOneWidget);
    expect(find.text('✅'), findsOneWidget); // 3 activities reach the first milestone
  });

  testWidgets('language switch in the parent zone changes the dashboard', (tester) async {
    final state = await makeState();
    await pumpApp(tester, state);
    await state.toggleLanguage();
    await tester.pumpAndSettle();
    expect(find.text('Hi, Aisyah!'), findsOneWidget);
    expect(find.text('Little Garden'), findsOneWidget);
    expect(state.storage.language, 'en');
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

  testWidgets('premium tiles sit under "coming soon" with a gentle lock', (tester) async {
    final state = await makeState();
    await pumpApp(tester, state);
    await tester.scrollUntilVisible(find.byKey(const Key('tile-bot-nelayan')), 300, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tile-bot-nelayan')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Family Pass'), findsWidgets);
    expect(find.textContaining('akan datang'), findsOneWidget);
  });
}

int _solve(String q) {
  for (var a = 0; a < 20; a++) {
    for (var b = 0; b < 20; b++) {
      for (final add in [true, false]) {
        final m = MathQuestion(a, b, add);
        if (m.text('ms') == q) return m.answer;
      }
    }
  }
  throw StateError('unknown question $q');
}
