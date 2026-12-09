import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/services/app_state.dart';
import 'core/services/audio_service.dart';
import 'core/services/mic_listener.dart';
import 'core/services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await HiveStorage.open();
  final state = AppState(
    storage: storage,
    audio: DeviceAudioService(),
    micFactory: DeviceMicListener.new,
  );
  runApp(KembaraApp(state: state));
}
