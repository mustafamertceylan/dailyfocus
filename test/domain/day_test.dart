import 'package:clock/clock.dart';
import 'package:dailyfocus/domain/day.dart';
import 'package:dailyfocus/domain/day_clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ay, yıl ve artık gün sınırları', () {
    expect(Day(2026, 12, 31).next, Day(2027, 1, 1));
    expect(Day(2028, 2, 28).next, Day(2028, 2, 29));
    expect(Day(2027, 1, 1).plus(-1), Day(2026, 12, 31));
    expect(Day(2027, 1, 2).daysSince(Day(2026, 12, 31)), 2);
  });

  test('hafta pazartesi başlar', () {
    expect(Day(2026, 12, 14).monday, Day(2026, 12, 14));
    expect(Day(2026, 12, 20).monday, Day(2026, 12, 14));
    expect(Day(2027, 1, 1).monday, Day(2026, 12, 28));
  });

  test('metin gidiş dönüşü ve geçersiz gün reddi', () {
    expect(Day.parse('2026-02-03').iso, '2026-02-03');
    for (final bad in ['2026-02-31', '2026-2-3', '15.12.2026', '']) {
      expect(() => Day.parse(bad), throwsFormatException, reason: bad);
    }
  });

  test('gün 00:00 da döner ve bir kez bildirilir', () {
    fakeAsync((async) {
      final clock = DayClock(async.getClock(DateTime(2026, 12, 15, 23, 59)));
      final seen = <Day>[];
      clock.changes.listen(seen.add);
      clock.start();
      async.elapse(const Duration(seconds: 59));
      expect(seen, isEmpty);
      async.elapse(const Duration(seconds: 1));
      expect(seen, [Day(2026, 12, 16)]);
      async.elapse(const Duration(days: 1));
      expect(seen, [Day(2026, 12, 16), Day(2026, 12, 17)]);
      clock.dispose();
    });
  });

  test('arka plandan dönünce kaçan gün değişimi yakalanır', () async {
    var now = DateTime(2026, 12, 15, 22);
    final clock = DayClock(Clock(() => now))..start();
    final next = clock.changes.first;
    now = DateTime(2026, 12, 18, 8);
    clock.refresh();
    expect(await next, Day(2026, 12, 18));
    clock.dispose();
  });
}
