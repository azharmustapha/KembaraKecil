import 'package:material_ui/material_ui.dart';

import '../../core/constants/theme.dart';
import '../../core/services/app_state.dart';
import '../profile/profile_form.dart';

/// Behind the parent gate (UR-06): language, child profiles, Family Pass info, privacy.
class ParentZoneScreen extends StatelessWidget {
  const ParentZoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final now = app.clock();
    return Scaffold(
      appBar: AppBar(title: Text(s.parentZone), backgroundColor: KK.sand),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(s.language, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'ms', label: Text('Bahasa Melayu')),
              ButtonSegment(value: 'en', label: Text('English')),
            ],
            selected: {app.lang},
            onSelectionChanged: (v) {
              if (v.first != app.lang) app.toggleLanguage();
            },
          ),
          const SizedBox(height: 28),
          Text(s.children, style: Theme.of(context).textTheme.titleLarge),
          for (final p in app.profiles)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Text(p.avatarEmoji, style: const TextStyle(fontSize: 28)),
              title: Text(p.nickname),
              subtitle: Text(s.ageLabel(p.ageInMonths(now))),
              trailing: app.profiles.length > 1
                  ? TextButton(onPressed: () => app.deleteProfile(p.id), child: Text(s.deleteChild))
                  : null,
            ),
          if (app.canAddProfile)
            FilledButton.tonal(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (ctx) => Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
                  child: SingleChildScrollView(child: ProfileForm(onSaved: () => Navigator.of(ctx).pop())),
                ),
              ),
              child: Text(s.addChild),
            )
          else
            Text(s.profileFull),
          const SizedBox(height: 28),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.eco_rounded, color: KK.goldLeaf),
                  const SizedBox(width: 8),
                  Expanded(child: Text(s.familyPass, style: Theme.of(context).textTheme.titleLarge)),
                ]),
                const SizedBox(height: 8),
                Text(s.familyPassBody),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.privacyTitle, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(s.privacyBody),
                const SizedBox(height: 8),
                Text(s.tempVoice, style: const TextStyle(fontStyle: FontStyle.italic)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
