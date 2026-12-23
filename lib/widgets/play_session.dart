import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/foreground_timer.dart';
import '../state/adventure_book.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';

// Count foreground play only. One wake-up per minute, never a frame ticker.
class PlaySession extends StatefulWidget {
  const PlaySession({
    super.key,
    required this.controller,
    required this.child,
    required this.guide,
    required this.icon,
    required this.color,
  });
  final AppController controller;
  final Widget child;
  final String guide;
  final IconData icon;
  final Color color;
  @override
  State<PlaySession> createState() => _PlaySessionState();
}

class _PlaySessionState extends State<PlaySession> with WidgetsBindingObserver {
  late final AdventureBook book = widget.controller.book;
  ForegroundTimer? _alarm;
  final _elapsed = Stopwatch();
  int _pending = 0;
  int _interval = 0;
  bool _rest = false;
  bool _active = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _active =
        (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) ==
        AppLifecycleState.resumed;
    _start();
  }

  void _start() {
    if (!_active || book.locked) return;
    final left = book.limit == 0 ? 60 : book.limit * 60 - book.seconds;
    _interval = math.min(left, 60 - book.seconds % 60);
    _elapsed
      ..reset()
      ..start();
    _alarm = ForegroundTimer(
      Duration(milliseconds: _interval * 1000 - _pending),
      () {
        if (!mounted) return;
        _elapsed.stop();
        _pending = 0;
        book.logTime(_interval);
        if (book.locked) {
          widget.controller.speech.stop();
          setState(() {});
        } else {
          if (book.seconds % 900 == 0) setState(() => _rest = true);
          _start();
        }
      },
    );
  }

  void _pause() {
    _alarm?.cancel();
    if (!_elapsed.isRunning) return;
    _elapsed.stop();
    _pending += _elapsed.elapsedMilliseconds;
    final seconds = _pending ~/ 1000;
    _pending %= 1000;
    if (seconds > 0) {
      book.logTime(seconds);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final next = state == AppLifecycleState.resumed;
    if (next == _active) return;
    _active = next;
    if (next) {
      _start();
      setState(() {});
    } else {
      _pause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pause();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (book.locked) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/images/story/calm.webp', height: 138),
                  Text(
                    'Waktu bermain hari ini selesai',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const Text(
                    'Minum air dan lihat ke luar jendela.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.home_rounded),
                    label: const Text('Ke Rumah Tarsius'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final p = context.palette;
    final tint = Color.alphaBlend(
      widget.color.withValues(alpha: .15),
      p.elevatedSurface,
    );
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) widget.controller.speech.stop();
      },
      child: Theme(
        data: Theme.of(context).copyWith(
          appBarTheme: Theme.of(context).appBarTheme.copyWith(
            backgroundColor: tint,
            scrolledUnderElevation: 0,
          ),
        ),
        child: Column(
          children: [
            Expanded(child: widget.child),
            if (_rest)
              Material(
                color: p.mangoAccent,
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Text(
                          'Yuk, istirahat sebentar! Minum air dan lihat ke luar jendela.',
                          style: TextStyle(color: p.onMangoAccent),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tutup pengingat',
                      onPressed: () => setState(() => _rest = false),
                      icon: Icon(Icons.close, color: p.onMangoAccent),
                    ),
                  ],
                ),
              ),
            Material(
              color: tint,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Icon(widget.icon, color: p.inkPrimary),
                      Expanded(
                        child: TextButton.icon(
                          onPressed: () =>
                              widget.controller.speech.speak(widget.guide),
                          icon: const Icon(Icons.volume_up_rounded),
                          label: const Text('Cara main'),
                        ),
                      ),
                      ListenableBuilder(
                        listenable: book,
                        builder: (_, _) => Row(
                          children: [
                            Icon(
                              Icons.monetization_on_rounded,
                              color: p.mangoShadow,
                            ),
                            Text(
                              ' ${book.coins} ',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            for (int i = 0; i < 3; i++)
                              Icon(
                                i < book.todayWins
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                size: 19,
                                color: i < book.todayWins
                                    ? p.mangoShadow
                                    : p.inkSecondary,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
