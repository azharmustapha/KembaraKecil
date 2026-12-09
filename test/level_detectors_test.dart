import 'package:flutter_test/flutter_test.dart';
import 'package:kembarakecil/core/utils/level_detectors.dart';

Duration ms(int v) => Duration(milliseconds: v);

void main() {
  group('NoiseFloorCalibrator', () {
    test('uses the median and finishes after its duration', () {
      final c = NoiseFloorCalibrator();
      var done = false;
      for (var t = 0; t <= 1000; t += 50) {
        done = c.add(t == 500 ? -5 : -48, ms(t)); // one loud spike is ignored
      }
      expect(done, isTrue);
      expect(c.floor, -48);
    });

    test('clamps silly floors', () {
      final c = NoiseFloorCalibrator()..add(-160, ms(0));
      expect(c.floor, -70);
    });
  });

  group('BlowDetector (Tiup Lilin)', () {
    test('a sustained strong puff completes after 400 ms', () {
      final d = BlowDetector(floorDb: -50); // threshold -32
      var won = false;
      for (var t = 0; t <= 450; t += 50) {
        won = d.add(-20, ms(t)) || won;
      }
      expect(won, isTrue);
      expect(d.done, isTrue);
    });

    test('quiet talking does not blow out the candle', () {
      final d = BlowDetector(floorDb: -50);
      for (var t = 0; t <= 3000; t += 50) {
        expect(d.add(-40, ms(t)), isFalse);
      }
      expect(d.progress, 0);
    });

    test('short taps separated by silence never add up', () {
      final d = BlowDetector(floorDb: -50);
      for (var t = 0; t <= 5000; t += 50) {
        final loud = t % 1000 < 100; // 100 ms bursts every second
        expect(d.add(loud ? -15 : -50, ms(t)), isFalse);
      }
    });

    test('a brief dip under 200 ms keeps progress', () {
      final d = BlowDetector(floorDb: -50);
      for (var t = 0; t <= 250; t += 50) {
        d.add(-20, ms(t));
      }
      d.add(-50, ms(300)); // 50 ms gap
      var won = false;
      for (var t = 350; t <= 500; t += 50) {
        won = d.add(-20, ms(t)) || won;
      }
      expect(won, isTrue);
    });

    test('reset allows a new candle', () {
      final d = BlowDetector(floorDb: -50);
      for (var t = 0; t <= 500; t += 50) {
        d.add(-20, ms(t));
      }
      d.reset();
      expect(d.done, isFalse);
      expect(d.progress, 0);
    });
  });

  group('SustainedVoiceDetector (Burung Hantu)', () {
    test('needs 1.5 s of continuous voice', () {
      final d = SustainedVoiceDetector(floorDb: -50); // threshold -38
      var wonAt = -1;
      for (var t = 0; t <= 2000; t += 50) {
        if (d.add(-30, ms(t))) wonAt = t;
      }
      expect(wonAt, 1500);
    });

    test('a break longer than 250 ms restarts the count', () {
      final d = SustainedVoiceDetector(floorDb: -50);
      for (var t = 0; t <= 1000; t += 50) {
        d.add(-30, ms(t));
      }
      for (var t = 1050; t <= 1400; t += 50) {
        d.add(-55, ms(t));
      }
      expect(d.progress, 0);
      var won = false;
      for (var t = 1450; t <= 2800; t += 50) {
        won = d.add(-30, ms(t)) || won;
      }
      expect(won, isFalse); // only 1.35 s since restart
    });
  });

  test('toDbfs', () {
    expect(toDbfs(1), 0);
    expect(toDbfs(0.1), closeTo(-20, 1e-9));
    expect(toDbfs(0), -160);
  });
}
