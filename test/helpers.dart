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
}

Future<AppState> makeState({bool withChild = true, FakeMic? mic, int birthYear = 2023}) async {
  final storage = MemoryStorage();
  if (withChild) {
    await storage.setProfiles([ChildProfile(id: 'c1', nickname: 'Aisyah', birthYear: birthYear, birthMonth: 3)]);
    await storage.setActiveProfileId('c1');
  }
  final m = mic ?? FakeMic();
  return AppState(
    storage: storage,
    audio: SilentAudioService(),
    micFactory: () => m,
    clock: () => DateTime(2026, 12, 9),
  );
}
