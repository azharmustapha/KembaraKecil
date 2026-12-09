import 'package:material_ui/material_ui.dart';

import '../../core/constants/theme.dart';
import '../../core/models/activities.dart';
import '../../core/services/app_state.dart';
import '../../core/widgets/parent_gate.dart';
import '../parent_zone/parent_zone_screen.dart';
import 'open_activity.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final child = app.active!;
    final months = child.ageInMonths(app.clock());
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.hello(child.nickname), style: Theme.of(context).textTheme.headlineMedium),
                        Text('${s.ageLabel(months)} · ${s.tagline}'),
                      ]),
                    ),
                    Semantics(
                      label: s.switchLangLabel,
                      button: true,
                      child: OutlinedButton(
                        key: const Key('lang-toggle'),
                        onPressed: app.toggleLanguage,
                        style: OutlinedButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size(56, 48)),
                        child: Text(s.switchLang, style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                    IconButton(
                      key: const Key('parent-zone'),
                      tooltip: s.parentZone,
                      icon: const Icon(Icons.lock_outline_rounded),
                      onPressed: () async {
                        if (await showParentGate(context) && context.mounted) {
                          Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ParentZoneScreen()));
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (child.isBaby(app.clock()))
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(s.babyNote, key: const Key('baby-note')))),
                ),
              ),
            for (final (i, module) in ActivityModule.values.indexed) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                sliver: SliverToBoxAdapter(
                  child: Text(moduleTitles[module]!.of(app.lang), style: Theme.of(context).textTheme.titleLarge),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 160,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final a in activities.where((a) => a.module == module))
                        _ActivityTile(activity: a, color: KK.moduleColors[i]),
                    ],
                  ),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity, required this.color});
  final Activity activity;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final free = activity.free;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: SizedBox(
        width: 160,
        child: Material(
          color: free ? color : color.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            key: Key('tile-${activity.id}'),
            borderRadius: BorderRadius.circular(24),
            onTap: () => openActivity(context, activity),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    if (free)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(10)),
                        child: Text(app.s.free, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      )
                    else
                      Semantics(
                        label: app.s.premium,
                        child: const Icon(Icons.eco_rounded, color: KK.goldLeaf, size: 22),
                      ),
                  ]),
                  const Spacer(),
                  Icon(_icons[activity.kind] ?? _moduleIcons[activity.module], size: 34,
                      color: free ? KK.bark.withValues(alpha: 0.75) : KK.bark.withValues(alpha: 0.35)),
                  const SizedBox(height: 6),
                  Text(
                    activity.title.of(app.lang),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: free ? KK.bark : KK.bark.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _icons = {
  ActivityKind.candle: Icons.cake_outlined,
  ActivityKind.owl: Icons.visibility_outlined,
  ActivityKind.breathing: Icons.spa_outlined,
  ActivityKind.rain: Icons.water_drop_outlined,
};

const _moduleIcons = {
  ActivityModule.oralMotor: Icons.air_rounded,
  ActivityModule.scavenger: Icons.back_hand_outlined,
  ActivityModule.grossMotor: Icons.directions_run_rounded,
  ActivityModule.calm: Icons.bedtime_outlined,
};
