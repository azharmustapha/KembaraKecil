import 'package:material_ui/material_ui.dart';

import '../../core/constants/theme.dart';
import '../../core/models/activities.dart';
import '../../core/models/rewards.dart';
import '../../core/services/app_state.dart';
import '../home/home_screen.dart';

/// All tokens the child can collect in their age band, plus milestone tokens.
class TokenCollectionScreen extends StatelessWidget {
  const TokenCollectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = app.s;
    final style = KK.band(app.band);
    final book = app.rewards;
    final list = activitiesFor(app.activeMonths).where((a) => a.free).toList();
    return Scaffold(
      appBar: AppBar(title: Text(s.myTokens), backgroundColor: style.sky.first),
      body: Container(
        decoration: BoxDecoration(gradient: LinearGradient(colors: style.sky, begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Text('🏅 ${s.tokenCount(book.total)}',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: KK.bark)),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: [
                for (final a in list)
                  SizedBox(
                    width: 100,
                    child: Column(children: [
                      TokenBadge(token: a.token, count: book.countOf(a.id), accent: style.accent, size: 84),
                      const SizedBox(height: 4),
                      Text(a.token.name.of(app.lang),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                    ]),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            Text('✨ ${s.milestonesTitle}', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final m in milestones)
              Card(
                child: ListTile(
                  leading: Opacity(
                    opacity: book.total >= m.need ? 1 : 0.3,
                    child: Text(m.token.emoji, style: const TextStyle(fontSize: 36)),
                  ),
                  title: Text(m.token.name.of(app.lang), style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(s.needActivities(m.need)),
                  trailing: Text(book.total >= m.need ? '✅' : '${book.total}/${m.need}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
