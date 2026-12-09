import 'package:flutter_test/flutter_test.dart';
import 'package:kembarakecil/core/i18n/voice.dart';
import 'package:kembarakecil/core/models/activities.dart';
import 'package:kembarakecil/core/models/age_band.dart';
import 'package:kembarakecil/core/models/child_profile.dart';
import 'package:kembarakecil/core/models/rewards.dart';
import 'package:kembarakecil/features/play/trace_shapes.dart';

void main() {
  test('age bands cover every month', () {
    expect(AgeBand.of(0), AgeBand.bayi);
    expect(AgeBand.of(23), AgeBand.bayi);
    expect(AgeBand.of(24), AgeBand.comel);
    expect(AgeBand.of(47), AgeBand.comel);
    expect(AgeBand.of(48), AgeBand.penjelajah);
    expect(AgeBand.of(72), AgeBand.pengembara);
    expect(AgeBand.of(140), AgeBand.pengembara);
  });

  test('every age band has free activities, and each free activity has its own token', () {
    for (final b in AgeBand.values) {
      expect(activitiesFor(b.minMonths).where((a) => a.free), isNotEmpty, reason: b.name);
    }
    final free = activities.where((a) => a.free).toList();
    expect(free.map((a) => a.token.emoji).toSet().length, free.length);
    expect(activitiesFor(30).map((a) => a.id), contains('lukis-titik'));
    expect(activitiesFor(30).map((a) => a.id), isNot(contains('kad-memori')));
  });

  test('reward book counts tokens and reports milestones once', () {
    final book = RewardBook();
    expect(book.add('a'), isNull);
    expect(book.add('b'), isNull);
    expect(book.add('a')!.need, 3);
    expect(book.countOf('a'), 2);
    expect(book.total, 3);
    expect(book.next!.need, 10);
    expect(RewardBook.fromMap({'a': 2, 'bad': -1, 3: 1}).total, 2);
  });

  test('profile avatar survives storage and bad values fall back', () {
    const p = ChildProfile(id: 'x', nickname: 'Ali', birthYear: 2022, birthMonth: 5, avatar: 4);
    expect(ChildProfile.fromMap(p.toMap())!.avatar, 4);
    expect(ChildProfile.fromMap({...p.toMap(), 'avatar': 99})!.avatar, 0);
    expect(ChildProfile.fromMap({'id': 'y', 'nickname': 'Old', 'birthYear': 2022, 'birthMonth': 1})!.avatar, 0);
  });

  test('voice keys are stable and every line has one', () {
    expect(voiceKey('Tahniah!'), voiceKey(' Tahniah! '));
    expect(voiceKey('Tahniah!'), isNot(voiceKey('Hebat!')));
    final lines = V.all();
    expect(lines.map((l) => l.ms), contains('Kamu dapat Lencana Kek Hari Jadi!'));
    expect(lines.length, greaterThan(40));
  });

  test('every trace shape can be finished, and half a shape is not enough', () {
    for (final b in AgeBand.values) {
      for (final shape in traceShapesFor(b)) {
        final dots = shape.dots();
        expect(dots.length, greaterThan(10), reason: shape.name.en);
        for (final d in dots) {
          expect(d.x, inInclusiveRange(0, 1));
          expect(d.y, inInclusiveRange(0, 1));
        }
        final half = TraceProgress(dots);
        for (final d in dots.take(dots.length ~/ 2)) {
          half.touch(d);
        }
        expect(half.done, isFalse, reason: shape.name.en);
        final all = TraceProgress(dots);
        for (final d in dots) {
          all.touch(d);
        }
        expect(all.done, isTrue);
      }
    }
  });
}
