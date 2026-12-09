import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kembarakecil/core/models/activities.dart';
import 'package:kembarakecil/core/models/child_profile.dart';
import 'package:kembarakecil/core/utils/parent_gate_logic.dart';

void main() {
  group('ChildProfile', () {
    const p = ChildProfile(id: '1', nickname: 'Adik', birthYear: 2024, birthMonth: 6);

    test('age in months and baby flag', () {
      expect(p.ageInMonths(DateTime(2026, 12, 9)), 30);
      expect(p.isBaby(DateTime(2026, 12, 9)), isFalse);
      expect(p.isBaby(DateTime(2025, 6, 1)), isTrue);
      expect(p.ageInMonths(DateTime(2024, 1, 1)), 0);
    });

    test('round-trips and rejects bad data', () {
      expect(ChildProfile.fromMap(p.toMap())!.nickname, 'Adik');
      expect(ChildProfile.fromMap({'id': '1', 'nickname': ' ', 'birthYear': 2024, 'birthMonth': 1}), isNull);
      expect(ChildProfile.fromMap({'id': '1', 'nickname': 'A', 'birthYear': 2024, 'birthMonth': 13}), isNull);
      expect(ChildProfile.fromMap('nonsense'), isNull);
    });
  });

  group('MathQuestion (parent gate)', () {
    test('answers stay positive and the text uses words, not digits', () {
      final r = Random(1);
      for (var i = 0; i < 200; i++) {
        final q = MathQuestion.random(r);
        expect(q.answer, greaterThan(0));
        expect(q.text('ms'), isNot(matches(RegExp(r'\d'))));
        expect(q.text('en'), isNot(matches(RegExp(r'\d'))));
        expect(q.check(' ${q.answer} '), isTrue);
        expect(q.check('${q.answer + 1}'), isFalse);
      }
    });

    test('Malay wording', () {
      expect(MathQuestion(7, 5, true).text('ms'), 'Berapakah tujuh tambah lima?');
      expect(MathQuestion(12, 3, false).text('en'), 'What is twelve minus three?');
    });
  });

  group('Activity matrix', () {
    test('the dossier\'s 8 free and 16 premium activities, plus 6 beta 1 additions', () {
      final free = activities.where((a) => a.free).map((a) => a.id).toSet();
      expect(free, containsAll(['tiup-lilin', 'burung-hantu', 'kapas-lembut', 'logam-sejuk',
          'lompat-katak', 'bangau-satu-kaki', 'hidu-bunga', 'hujan-atap-zink']));
      expect(free, containsAll(['cari-warna', 'cari-bentuk', 'lukis-titik', 'pop-belon', 'padan-bayang', 'kad-memori']));
      expect(free, hasLength(14));
      expect(activities.where((a) => !a.free), hasLength(16));
    });

    test('every free activity has BM and EN text and ids are unique', () {
      final ids = <String>{};
      for (final a in activities) {
        expect(ids.add(a.id), isTrue, reason: a.id);
        expect(a.title.ms, isNotEmpty);
        expect(a.title.en, isNotEmpty);
        for (final s in a.steps) {
          expect(s.say.ms, isNotEmpty);
          expect(s.say.en, isNotEmpty);
        }
      }
    });

    test('guided activities have steps and physical ones carry a safety note', () {
      for (final a in activities.where((a) => a.kind == ActivityKind.scavenger || a.kind == ActivityKind.animalMove)) {
        expect(a.steps, isNotEmpty, reason: a.id);
        expect(a.safety, isNotNull, reason: a.id);
      }
    });
  });
}
