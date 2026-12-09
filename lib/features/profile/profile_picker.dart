import 'package:material_ui/material_ui.dart';

import '../../core/constants/theme.dart';
import '../../core/models/age_band.dart';
import '../../core/models/child_profile.dart';
import '../../core/services/app_state.dart';
import 'profile_form.dart';

/// After signing in: "Who is playing today?" Each child opens a dashboard with
/// only the activities for their age range.
class ProfilePickerScreen extends StatelessWidget {
  const ProfilePickerScreen({super.key});

  void _add(BuildContext context) => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (ctx) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(child: ProfileForm(onSaved: () => Navigator.of(ctx).pop())),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final now = app.clock();
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF2D9), Color(0xFFE6F3E0)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              Row(children: [
                const Spacer(),
                TextButton.icon(
                  key: const Key('sign-out'),
                  onPressed: app.signOut,
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(s.signOut),
                ),
              ]),
              const SizedBox(height: 8),
              Text(s.whoPlays,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: KK.bark)),
              const SizedBox(height: 24),
              if (app.profiles.isEmpty)
                Card(child: Padding(padding: const EdgeInsets.all(20), child: const ProfileForm()))
              else
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (final p in app.profiles) _ChildBubble(child: p, now: now, last: p.id == app.lastChildId),
                    if (app.canAddProfile)
                      _AddBubble(label: s.addChild, onTap: () => _add(context)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChildBubble extends StatelessWidget {
  const _ChildBubble({required this.child, required this.now, required this.last});
  final ChildProfile child;
  final DateTime now;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final band = AgeBand.of(child.ageInMonths(now));
    final style = KK.band(band);
    return GestureDetector(
      key: Key('child-${child.id}'),
      onTap: () => app.choose(child),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: style.sky, begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: last ? style.accent : Colors.white, width: 3),
          boxShadow: [BoxShadow(color: style.accent.withValues(alpha: 0.2), blurRadius: 14, offset: const Offset(0, 6))],
        ),
        child: Column(children: [
          Text(child.avatarEmoji, style: const TextStyle(fontSize: 64)),
          Text(child.nickname,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: KK.bark)),
          Text('${band.emoji} ${band.range.of(app.lang)}', style: TextStyle(color: style.accent, fontWeight: FontWeight.w800)),
        ]),
      ),
    );
  }
}

class _AddBubble extends StatelessWidget {
  const _AddBubble({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        key: const Key('add-child'),
        onTap: onTap,
        child: Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: KK.sandDark, width: 3),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.add_circle_outline_rounded, size: 48, color: KK.sageDark),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
          ]),
        ),
      );
}
