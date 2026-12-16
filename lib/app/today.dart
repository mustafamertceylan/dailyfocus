import 'dart:async';

import 'package:flutter/widgets.dart';

import '../domain/day.dart';
import '../domain/day_clock.dart';

/// Ekranların gösterdiği "bugün". Gece yarısında ve uygulamaya dönüldüğünde
/// yenilenir; işlemler [day] üzerinden yapılır (D8).
class Today extends ChangeNotifier with WidgetsBindingObserver {
  Today(this._clock) : _day = _clock.today {
    _clock.start();
    _changes = _clock.changes.listen((_) => _sync());
    WidgetsBinding.instance.addObserver(this);
  }

  final DayClock _clock;
  late final StreamSubscription<Day> _changes;
  Day _day;

  Day get day => _day;
  DateTime get now => _clock.now;

  void _sync() {
    _day = _clock.today;
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _clock.refresh();
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _changes.cancel();
    _clock.dispose();
    super.dispose();
  }
}
