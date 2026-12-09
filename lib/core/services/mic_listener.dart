import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';

/// Streams microphone loudness (dBFS) every 50 ms (UR-02). Audio is captured
/// to memory only so the level can be read, then dropped: nothing is saved
/// or sent anywhere.
abstract class MicListener {
  Future<bool> requestPermission();
  Future<Stream<double>> start();
  Future<void> stop();
}

class DeviceMicListener implements MicListener {
  final AudioRecorder _rec = AudioRecorder();
  StreamSubscription<Uint8List>? _drain;

  @override
  Future<bool> requestPermission() => _rec.hasPermission();

  @override
  Future<Stream<double>> start() async {
    final pcm = await _rec.startStream(const RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: 16000,
      numChannels: 1,
      echoCancel: false,
      noiseSuppress: false,
      autoGain: false,
    ));
    _drain = pcm.listen((_) {}); // discard samples immediately
    return _rec
        .onAmplitudeChanged(const Duration(milliseconds: 50))
        .map((a) => a.current);
  }

  @override
  Future<void> stop() async {
    await _drain?.cancel();
    _drain = null;
    if (await _rec.isRecording()) await _rec.stop();
  }
}
