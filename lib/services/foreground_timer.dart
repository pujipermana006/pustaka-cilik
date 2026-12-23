import 'dart:async';

import 'package:flutter/widgets.dart';

/// Counts only active play time. No polling or catch-up ticks in the background.
class ForegroundTimer with WidgetsBindingObserver {
  ForegroundTimer(Duration delay, VoidCallback callback)
    : this._(delay, (_) => callback(), false);

  ForegroundTimer.periodic(
    Duration interval,
    void Function(ForegroundTimer) callback,
  ) : this._(interval, callback, true);

  ForegroundTimer._(this._interval, this._callback, this._periodic)
    : _remaining = _interval {
    final binding = WidgetsBinding.instance;
    binding.addObserver(this);
    didChangeAppLifecycleState(
      binding.lifecycleState ?? AppLifecycleState.resumed,
    );
  }

  final Duration _interval;
  final void Function(ForegroundTimer) _callback;
  final bool _periodic;
  final _elapsed = Stopwatch();
  Duration _remaining;
  Timer? _timer;
  bool _cancelled = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cancelled) return;
    if (state == AppLifecycleState.resumed) {
      _schedule();
    } else if (_timer != null) {
      _timer!.cancel();
      _timer = null;
      _elapsed.stop();
      _remaining -= _elapsed.elapsed;
      if (_remaining.isNegative) _remaining = Duration.zero;
    }
  }

  void _schedule() {
    if (_timer != null) return;
    _elapsed
      ..reset()
      ..start();
    _timer = Timer(_remaining, _fire);
  }

  void _fire() {
    _timer = null;
    if (_periodic) {
      _remaining = _interval;
      _schedule();
    } else {
      cancel();
    }
    _callback(this);
  }

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    _elapsed.stop();
    _timer?.cancel();
    _timer = null;
    WidgetsBinding.instance.removeObserver(this);
  }
}
