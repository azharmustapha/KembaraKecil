import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:screen_brightness/screen_brightness.dart';

/// Screen-Sleep (UR-03): during physical phases, after [idle] without touch the
/// screen dims by 85% (system brightness for this app, plus a dark overlay as a
/// fallback). Any touch wakes it.
class ScreenSleep extends StatefulWidget {
  const ScreenSleep({
    super.key,
    required this.active,
    required this.child,
    this.idle = const Duration(seconds: 10),
    this.useSystemBrightness = true,
  });

  final bool active;
  final Widget child;
  final Duration idle;
  final bool useSystemBrightness;

  /// Dimming amount required by UR-03.
  static const double dimAmount = 0.85;

  @override
  State<ScreenSleep> createState() => ScreenSleepState();
}

class ScreenSleepState extends State<ScreenSleep> {
  Timer? _timer;
  bool _dimmed = false;
  bool get dimmed => _dimmed;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void didUpdateWidget(ScreenSleep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      widget.active ? _arm() : _wake(rearm: false);
    }
  }

  void _arm() {
    _timer?.cancel();
    if (!widget.active) return;
    _timer = Timer(widget.idle, _sleep);
  }

  void _sleep() {
    if (!mounted || !widget.active) return;
    setState(() => _dimmed = true);
    if (widget.useSystemBrightness) {
      ScreenBrightness.instance
          .setApplicationScreenBrightness(1 - ScreenSleep.dimAmount)
          .catchError((_) {});
    }
  }

  void _wake({bool rearm = true}) {
    if (_dimmed) {
      setState(() => _dimmed = false);
      if (widget.useSystemBrightness) {
        ScreenBrightness.instance.resetApplicationScreenBrightness().catchError((_) {});
      }
    }
    if (rearm) _arm();
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_dimmed && widget.useSystemBrightness) {
      ScreenBrightness.instance.resetApplicationScreenBrightness().catchError((_) {});
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _wake(),
      child: Stack(
        children: [
          widget.child,
          IgnorePointer(
            child: AnimatedOpacity(
              key: const Key('screen-sleep-overlay'),
              opacity: _dimmed ? ScreenSleep.dimAmount : 0,
              duration: const Duration(seconds: 2),
              child: const ColoredBox(color: Colors.black, child: SizedBox.expand()),
            ),
          ),
        ],
      ),
    );
  }
}
