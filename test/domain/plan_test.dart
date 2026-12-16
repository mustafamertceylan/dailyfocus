import 'package:dailyfocus/domain/day.dart';
import 'package:dailyfocus/domain/models.dart';
import 'package:dailyfocus/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';

final today = Day(2026, 12, 15);

PlanRecord plan(
  String id, {
  ItemType type = ItemType.task,
  Priority priority = Priority.medium,
  bool mandatory = false,
  Day? due,
  Day? done,
  int order = 0,
}) => PlanRecord(
  Item(
    id: id,
    type: type,
    title: id,
    priority: priority,
    isMandatory: mandatory,
    dueDay: due ?? today,
    startDay: today.plus(-30),
    createdAt: DateTime(2026, 12).add(Duration(minutes: order)),
  ),
  completedDay: done,
);

void main() {
  group('D13 yüzde', () {
    test('10 işten 5 i yüzde 50', () {
      expect(const Progress(5, 10).percent, 50);
    });
    test('aşağı yuvarlanır, plan yoksa değer yoktur', () {
      expect(const Progress(2, 3).percent, 66);
      expect(const Progress(199, 200).percent, 99);
      expect(const Progress(0, 0).percent, isNull);
    });
    test('kaydı olmayan öncelik satırı gelmez, yüksek üstte', () {
      final summary = DaySummary.of(today, [
        plan('a', priority: Priority.low),
        plan('b', priority: Priority.high, done: today),
      ]);
      expect(summary.byPriority.keys, [Priority.high, Priority.low]);
      expect(summary.byPriority[Priority.high], const Progress(1, 1));
    });
  });

  test('D12 hedef yalnız bitiş ya da tamamlandığı gün sayılır', () {
    final end = today.plus(10);
    final open = plan('h', type: ItemType.goal, due: end);
    expect(open.countsOn(today), isFalse);
    expect(open.countsOn(end), isTrue);
    final early = plan('h', type: ItemType.goal, due: end, done: today);
    expect(early.isDoneOn(today), isTrue);
    expect(early.countsOn(end), isFalse);
  });

  test('D21 sıra: açık, öncelik, zorunlu, eklenme', () {
    final list = [
      plan('bitti', priority: Priority.high, done: today),
      plan('orta2', order: 2),
      plan('orta1', order: 1),
      plan('ortaZorunlu', mandatory: true, order: 3),
      plan('yuksek', priority: Priority.high, order: 4),
    ]..sort(comparePlans);
    expect(list.map((r) => r.item.id), [
      'yuksek',
      'ortaZorunlu',
      'orta1',
      'orta2',
      'bitti',
    ]);
  });

  test('D20 hedef son 7 günde ya da süresi geçince açılır', () {
    bool expanded(int days) => isGoalExpanded(
      plan('h', type: ItemType.goal, due: today.plus(days)).item,
      today,
    );
    expect(expanded(8), isFalse);
    expect(expanded(7), isTrue);
    expect(expanded(-3), isTrue);
  });

  test('D22 zorunlu vurgusu: yalnız bugünün açık kaydı, 20:00 sonrası', () {
    final evening = DateTime(2026, 12, 15, 20);
    bool alert(PlanRecord record, [DateTime? now]) =>
        needsMandatoryAlert(record, now ?? evening);
    final item = plan('z', mandatory: true);
    expect(alert(item), isTrue);
    expect(alert(item, DateTime(2026, 12, 15, 19, 59)), isFalse);
    expect(alert(plan('n')), isFalse);
    expect(alert(plan('z', mandatory: true, done: today)), isFalse);
    for (final days in [-1, 1]) {
      final other = plan('z', mandatory: true, due: today.plus(days));
      expect(alert(other), isFalse);
    }
  });
}
