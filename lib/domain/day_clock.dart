import 'dart:async';

import 'package:clock/clock.dart';

import 'day.dart';

/// Uygulamanın tek "şimdi" kaynağı.
///
/// Gün 00:00'da döner. Uygulama arka plandan dönünce [refresh] çağrılmalıdır;
/// uyuyan telefonda zamanlayıcı çalışmamış olabilir.
class DayClock {
  DayClock([this._clock = const Clock()]);

  final Clock _clock;
  final _changes = StreamController<Day>.broadcast();
  Timer? _timer;
  late Day _lastSeen = today;

  DateTime get now => _clock.now();
  Day get today => Day.of(now);

  /// Gün değiştikçe yeni günü yayar.
  Stream<Day> get changes => _changes.stream;

  void start() {
    _lastSeen = today;
    _schedule();
  }

  void refresh() {
    final current = today;
    if (current != _lastSeen) {
      _lastSeen = current;
      _changes.add(current);
    }
    _schedule();
  }

  void dispose() {
    _timer?.cancel();
    _changes.close();
  }

  void _schedule() {
    _timer?.cancel();
    final moment = now;
    final midnight = DateTime(moment.year, moment.month, moment.day + 1);
    _timer = Timer(midnight.difference(moment), refresh);
  }
}
