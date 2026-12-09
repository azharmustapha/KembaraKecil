import 'package:material_ui/material_ui.dart';

import '../../core/constants/theme.dart';
import '../../core/models/activities.dart';
import '../../core/models/age_band.dart';
import '../../core/services/app_state.dart';
import '../../core/widgets/parent_gate.dart';
import '../parent_zone/parent_zone_screen.dart';
import '../rewards/token_collection_screen.dart';
import 'open_activity.dart';

const moduleEmoji = {
  ActivityModule.oralMotor: '🌬️',
  ActivityModule.scavenger: '🔍',
  ActivityModule.grossMotor: '🐾',
  ActivityModule.play: '🎨',
  ActivityModule.calm: '🌙',
};

/// The child's dashboard. Colours, pictures and the activity list follow the
/// child's age band; tokens collected are shown near the top.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final child = app.active!;
    final months = app.activeMonths;
    final band = app.band;
    final style = KK.band(band);
    final list = activitiesFor(months);
    final free = list.where((a) => a.free).toList();
    final soon = list.where((a) => !a.free).toList();
    final book = app.rewards;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: style.sky, begin: Alignment.topCenter, end: Alignment.bottomCenter),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Top bar
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Semantics(
                        button: true,
                        label: s.switchChild,
                        child: GestureDetector(
                          key: const Key('switch-child'),
                          onTap: app.switchChild,
                          child: Container(
                            width: 60,
                            height: 60,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: style.accent, width: 3),
                            ),
                            child: Text(child.avatarEmoji, style: const TextStyle(fontSize: 34)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.hello(child.nickname),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: KK.bark),
                            ),
                            Text(s.ageLabel(months), style: const TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      IconButton(
                        key: const Key('parent-zone'),
                        tooltip: s.parentZone,
                        icon: const Icon(Icons.lock_outline_rounded),
                        onPressed: () async {
                          if (await showParentGate(context) && context.mounted) {
                            Navigator.of(context)
                                .push(MaterialPageRoute<void>(builder: (_) => const ParentZoneScreen()));
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              // Band hero with token progress
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: _BandHero(band: band, style: style),
                ),
              ),
              if (band == AgeBand.bayi)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(s.babyNote, key: const Key('baby-note')),
                      ),
                    ),
                  ),
                ),
              // Token strip
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 8, 6),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(child: Text('🏅 ${s.myTokens}', style: Theme.of(context).textTheme.titleLarge)),
                      TextButton(
                        key: const Key('see-tokens'),
                        onPressed: () =>
                            Navigator.of(context)
                                .push(MaterialPageRoute<void>(builder: (_) => const TokenCollectionScreen())),
                        child: Text(
                          s.seeAll,
                          style: TextStyle(color: style.accent, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 96,
                  child: ListView(
                    key: const Key('token-strip'),
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final a in free) TokenBadge(token: a.token, count: book.countOf(a.id), accent: style.accent),
                    ],
                  ),
                ),
              ),
              // Activities by module
              for (final module in ActivityModule.values)
                if (free.any((a) => a.module == module)) ...[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        '${moduleEmoji[module]} ${moduleTitles[module]!.of(app.lang)}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: style.tileHeight,
                      ),
                      delegate: SliverChildListDelegate([
                        for (final a in free.where((a) => a.module == module))
                          _ActivityTile(activity: a, count: book.countOf(a.id), accent: style.accent),
                      ]),
                    ),
                  ),
                ],
              if (soon.isNotEmpty) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  sliver: SliverToBoxAdapter(
                    child: Text('🌱 ${s.comingSoon}', style: Theme.of(context).textTheme.titleLarge),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 86,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [for (final a in soon) _SoonTile(activity: a)],
                    ),
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BandHero extends StatelessWidget {
  const _BandHero({required this.band, required this.style});
  final AgeBand band;
  final BandStyle style;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final book = app.rewards;
    final next = book.next;
    final prevNeed = book.reached.isEmpty ? 0 : book.reached.last.need;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: style.accent.withValues(alpha: 0.18), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(band.emoji, style: const TextStyle(fontSize: 48)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      band.title.of(app.lang),
                      key: const Key('band-title'),
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: style.accent),
                    ),
                    Text(band.range.of(app.lang), style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              Text(style.decor.skip(1).take(2).join(' '), style: const TextStyle(fontSize: 24)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFFFFF0C9), borderRadius: BorderRadius.circular(16)),
                child: Text(
                  '🏅 ${s.tokenCount(book.total)}',
                  key: const Key('token-total'),
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  next == null
                      ? '👑'
                      : (book.total == 0
                            ? s.noTokens
                            : s.nextMilestone(next.need - book.total, next.token.name.of(app.lang))),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (next != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (book.total - prevNeed) / (next.need - prevNeed),
                minHeight: 12,
                color: style.accent,
                backgroundColor: KK.sandDark,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A round token: bright when collected (with a count), faded when not yet.
class TokenBadge extends StatelessWidget {
  const TokenBadge({super.key, required this.token, required this.count, required this.accent, this.size = 72});
  final Token token;
  final int count;
  final Color accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    final got = count > 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: got ? const Color(0xFFFFF4D6) : Colors.white.withValues(alpha: 0.5),
              border: Border.all(color: got ? KK.goldLeaf : Colors.white, width: 3),
            ),
            child: Opacity(
              opacity: got ? 1 : 0.25,
              child: Text(token.emoji, style: TextStyle(fontSize: size * 0.48)),
            ),
          ),
          if (count > 1)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(12)),
                child: Text(
                  '×$count',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity, required this.count, required this.accent});
  final Activity activity;
  final int count;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final color = KK.tileColors[activity.module]!;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(26),
      elevation: 1,
      shadowColor: accent.withValues(alpha: 0.3),
      child: InkWell(
        key: Key('tile-${activity.id}'),
        borderRadius: BorderRadius.circular(26),
        onTap: () => openActivity(context, activity),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (activity.levels > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(10)),
                      child: Text(
                        app.s.levels(activity.levels),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                      ),
                    ),
                  const Spacer(),
                  if (count > 0) Text(activity.token.emoji, style: const TextStyle(fontSize: 20)),
                ],
              ),
              Expanded(
                child: Center(child: Text(activity.emoji, style: const TextStyle(fontSize: 52))),
              ),
              Text(
                activity.title.of(app.lang),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: KK.bark, height: 1.15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SoonTile extends StatelessWidget {
  const _SoonTile({required this.activity});
  final Activity activity;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          key: Key('tile-${activity.id}'),
          borderRadius: BorderRadius.circular(20),
          onTap: () => openActivity(context, activity),
          child: Container(
            width: 140,
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                const Icon(Icons.eco_rounded, color: KK.goldLeaf),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    activity.title.of(app.lang),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: KK.bark.withValues(alpha: 0.7)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
