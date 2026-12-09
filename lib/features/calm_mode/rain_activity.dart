import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/constants/theme.dart';
import '../../core/models/activities.dart';
import '../../core/services/app_state.dart';
import '../../core/widgets/activity_frame.dart';

/// Hujan Atap Zink: ambient rain that stops by itself. Free plan: 5 minutes,
/// with a 60-second fade-out (UR-05). The screen sleeps while it plays.
class RainActivity extends StatefulWidget {
  const RainActivity({super.key, required this.activity, this.length = const Duration(minutes: 5)});
  final Activity activity;
  final Duration length;
  static const fade = Duration(seconds: 60);

  @override
  State<RainActivity> createState() => _RainActivityState();
}

class _RainActivityState extends State<RainActivity> {
  Timer? _tick;
  Duration _left = Duration.zero;
  bool _playing = false;
  bool _over = false;
  bool _fading = false;
  late final _audio = AppScope.of(context).audio;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _audio;
  }

  Future<void> _start() async {
    setState(() {
      _playing = true;
      _over = false;
      _fading = false;
      _left = widget.length;
    });
    try {
      await _audio.playLoop('assets/audio/ambient/rain.wav', volume: 0.8);
    } catch (_) {}
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _left -= const Duration(seconds: 1));
      if (!_fading && _left <= RainActivity.fade) {
        _fading = true;
        _audio.fadeOutLoop(_left).catchError((_) {});
      }
      if (_left <= Duration.zero) _finish();
    });
  }

  void _finish() {
    _tick?.cancel();
    // Bedtime: the token is given quietly, no confetti or praise.
    AppScope.of(context).awardToken(widget.activity);
    setState(() {
      _playing = false;
      _over = true;
    });
  }

  void _stop() {
    _tick?.cancel();
    _audio.stopLoop().catchError((_) {});
    setState(() => _playing = false);
  }

  @override
  void dispose() {
    _tick?.cancel();
    _audio.stopLoop().catchError((_) {});
    super.dispose();
  }

  String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context).s;
    final style = Theme.of(context).textTheme.titleLarge?.copyWith(color: KK.sand);
    return ActivityFrame(
      activity: widget.activity,
      dark: true,
      sleepActive: _playing,
      bottom: _playing
          ? BigBottomButton(label: s.stop, icon: Icons.stop_rounded, onPressed: _stop)
          : BigBottomButton(label: _over ? s.again : s.start, icon: Icons.play_arrow_rounded, onPressed: _start),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.water_drop_outlined, size: 120, color: KK.sage),
          const SizedBox(height: 24),
          if (_playing) Text(s.rainLeft(_fmt(_left)), key: const Key('rain-left'), style: style),
          if (_over) Text(s.rainOver, style: style, textAlign: TextAlign.center),
          if (!_playing && !_over)
            Text(widget.activity.benefit.of(AppScope.of(context).lang),
                style: style, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
