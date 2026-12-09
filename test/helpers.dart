import 'dart:async';

import 'package:kembarakecil/core/models/child_profile.dart';
import 'package:kembarakecil/core/services/app_state.dart';
import 'package:kembarakecil/core/services/audio_service.dart';
import 'package:kembarakecil/core/services/mic_listener.dart';
import 'package:kembarakecil/core/services/storage_service.dart';

class FakeMic implements MicListener {
  FakeMic({this.allowed = true});
  bool allowed;
  final controller = StreamController<double>.broadcast();
  bool stopped = false;
  @override
  Future<bool> requestPermission() async => allowed;
  @override
  Future<Stream<double>> start() async => controller.stream;
  @override
  Future<void> stop() async => stopped = true;
  int resumed = 0;
  @override
  Future<void> resume() async => resumed++;
}

/// Today in tests is 9 Dec 2026. A child born March 2023 is 3 (band 2–3).
/// With [pick] the app is signed in and the child chosen, as after the
/// welcome and "who is playing" screens.
Future<AppState> makeState({bool withChild = true, FakeMic? mic, int birthYear = 2023, bool pick = true}) async {
  final storage = MemoryStorage();
  final child = ChildProfile(id: 'c1', nickname: 'Aisyah', birthYear: birthYear, birthMonth: 3);
  if (withChild) {
    await storage.setProfiles([child]);
  }
  final m = mic ?? FakeMic();
  final state = AppState(
    storage: storage,
    audio: SilentAudioService(),
    micFactory: () => m,
    clock: () => DateTime(2026, 12, 9),
  );
  if (withChild && pick) {
    state.signIn();
    await state.choose(child);
  }
  return state;
}
