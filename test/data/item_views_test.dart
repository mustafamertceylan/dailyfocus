import 'package:dailyfocus/domain/habit.dart';
import 'package:dailyfocus/domain/models.dart';
import 'package:dailyfocus/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  test('D20 bugün bütün açık hedefleri getirir, bitişi yakın üstte', () async {
    await app.goal('uzak', d15.plus(60));
    await app.goal('yakın', d15.plus(12));
    final late = await app.addOn(
      d13,
      ItemDraft(title: 'geçti', type: ItemType.goal, dueDay: d14),
    );
    final view = await app.view(d15);
    expect(titles(view.goals), ['geçti', 'yakın', 'uzak']);
    expect(view.overdue, isEmpty, reason: 'süresi geçen hedef görev değil');
    expect(view.summary.progress, const Progress(0, 0));
    await app.items.complete(late, d15);
    expect(titles((await app.view(d15)).goals).last, 'geçti');
  });

  test('D14 kalanlar ve işaretlenmemiş alışkanlıklar', () async {
    await app.items.complete(await app.task('bitti'), d15);
    await app.task('kaldı');
    await app.goal('bugün biten hedef', d15);
    await app.goal('ileride', d16);
    await app.items.create(
      const ItemDraft(title: 'Kitap', type: ItemType.habit),
    );
    final view = await app.view(d15);
    expect(titles(view.remaining), ['kaldı', 'bugün biten hedef']);
    expect(view.unmarkedHabits.single.item.title, 'Kitap');
  });

  test('süren haftada yalnız bugüne kadarki günler toplanır', () async {
    final monday = await app.addOn(d14, const ItemDraft(title: 'a'));
    await app.items.complete(monday, d14);
    await app.task('b');
    await app.task('c', due: d16);
    final habit = await app.addOn(
      d15.plus(-7),
      const ItemDraft(title: 'h', type: ItemType.habit, weeklyTarget: 1),
    );
    await app.items.complete(habit, d15);
    final week = await app.items.weekView(d15, today: d15);
    expect(week.days.map((d) => d.day), [
      for (var i = 0; i < 7; i++) d14.plus(i),
    ]);
    expect(week.days[2].progress, const Progress(0, 1));
    expect(week.progressToDate, const Progress(1, 2));
    expect(week.habits.single.result.status, HabitWeekStatus.met);
  });

  test('günden güne sarkan iş haftada bir kez sayılır', () async {
    final id = await app.addOn(d14, const ItemDraft(title: 'a'));
    await app.items.move([id], d15);
    app.goTo(d16);
    await app.items.move([id], d16);
    await app.items.complete(id, d16);
    final week = await app.items.weekView(d16, today: d16);
    expect(week.progressToDate, const Progress(1, 1));
    expect(week.slips, 2);
    expect(week.days.first.progress, const Progress(0, 1));
  });

  test('yeni alışkanlığın ilk haftası hedefe yetmeyebilir', () async {
    for (final target in [6, 7]) {
      await app.items.create(
        ItemDraft(title: '$target', type: ItemType.habit, weeklyTarget: target),
      );
    }
    final week = await app.items.weekView(d15, today: d15);
    expect(
      {
        for (final (:habit, :result) in week.habits)
          habit.item.title: habit.canStillMeet(result, today: d15),
      },
      {'6': true, '7': false},
    );
  });

  test('izlenen görünüm her yazmada yenilenir', () async {
    final expected = expectLater(
      app.items.watchDay(d15, today: d15).map((v) => v.summary.progress),
      emitsInOrder([
        const Progress(0, 0),
        const Progress(0, 1),
        const Progress(1, 1),
      ]),
    );
    await pumpEventQueue();
    final id = await app.task('x');
    await pumpEventQueue();
    await app.items.complete(id, d15);
    await expected;
  });
}
