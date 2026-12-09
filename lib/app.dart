import 'package:material_ui/material_ui.dart';

import 'core/constants/theme.dart';
import 'core/services/app_state.dart';
import 'features/home/home_screen.dart';
import 'features/login/welcome_screen.dart';
import 'features/profile/profile_picker.dart';

class KembaraApp extends StatelessWidget {
  const KembaraApp({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'KembaraKecil',
          debugShowCheckedModeBanner: false,
          theme: KK.theme(),
          locale: Locale(state.lang),
          home: !state.signedIn
              ? const WelcomeScreen()
              : state.active == null
                  ? const ProfilePickerScreen()
                  : const HomeScreen(),
        ),
      ),
    );
  }
}
