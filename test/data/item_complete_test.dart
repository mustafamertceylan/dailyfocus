import 'package:dailyfocus/domain/models.dart';
import 'package:dailyfocus/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const _fatura = ItemDraft(title: 'Fatura');
const _habit = ItemDraft(title: 'h', type: ItemType.habit);

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  test('10 işten 5 i bitince yüzde 50', () async {
    for (var i = 0; i < 10; i++) {
      final id = await app.task('$i');
      if (i.isEven) await app.items.complete(id, d15);
    }
    expect((await app.progress(d15)).percent, 50);
  });

  test('D1 geciken görev taşınmaz, kaybolmaz', () async {
    final id = await app.addOn(d13, _fatura);
    expect(titles((await app.view(d15)).overdue), ['Fatura']);
    app.goTo(d15.plus(40));
    expect(titles((await app.view(app.today)).overdue), ['Fatura']);
    expect((await app.items.find(id))!.dueDay, d13);
  });

  test('D6 Gecikenlerden işaretleme geçmiş günü değiştirmez', () async {
    final id = await app.addOn(d14, _fatura);
    await app.items.complete(id, d15);
    expect(await app.progress(d14), const Progress(0, 1));
    expect(await app.progress(d15), const Progress(1, 1));
    expect((await app.view(d15)).overdue, isEmpty);
  });

  test('D6 geçmiş günün görünümünden işaretleme o günü değiştirir', () async {
    final id = await app.addOn(d14, _fatura);
    await app.items.complete(id, d14);
    expect(await app.progress(d14), const Progress(1, 1));
    expect(await app.progress(d15), const Progress(0, 0));
  });

  test('başka günde bitmiş iş geçmiş güne düzeltilir, geri alınır', () async {
    final id = await app.addOn(d14, _fatura);
    await app.items.complete(id, d15);
    final undo = await app.items.complete(id, d14);
    expect(await app.progress(d14), const Progress(1, 1));
    expect(await app.progress(d15), const Progress(0, 0));
    expect(await undo(), isTrue);
    expect(await app.progress(d14), const Progress(0, 1));
    expect(await app.progress(d15), const Progress(1, 1));
  });

  test('erken biten iş yalnız bittiği gün sayılır', () async {
    final id = await app.task('x', due: d16);
    await app.items.complete(id, d15);
    expect(await app.progress(d15), const Progress(1, 1));
    expect(await app.progress(d16), const Progress(0, 0));
  });

  test('D7 gelecek güne tamamlama yazılmaz', () async {
    final task = await app.task('x', due: d16);
    final habit = await app.items.create(_habit);
    for (final id in [task, habit]) {
      await expectLater(
        app.items.complete(id, d16),
        violates(Violation.futureCompletion),
      );
    }
  });

  test('D7 alışkanlık başladığı günden öncesine işaretlenemez', () async {
    final id = await app.items.create(_habit);
    await expectLater(
      app.items.complete(id, d14),
      violates(Violation.beforeStart),
    );
  });

  test('D8 gece yarısından sonra ekranda görünen güne yazılır', () async {
    final id = await app.task('x');
    app.now = DateTime(2026, 12, 16, 0, 0, 5);
    await app.items.complete(id, d15);
    expect(await app.progress(d15), const Progress(1, 1));
    expect(await app.progress(d16), const Progress(0, 0));
  });

  test('D8 eklemede ve ertelemede görünen gün geçerlidir', () async {
    final old = await app.task('eski');
    app.now = DateTime(2026, 12, 16, 0, 0, 5);
    final id = await app.items.create(_fatura, shownToday: d15);
    expect((await app.items.find(id))!.dueDay, d15);
    await app.items.moveToTomorrow([old], shownToday: d15);
    expect((await app.items.find(old))!.dueDay, d16);
    expect((await app.view(d15)).summary.postponedCount, 1);
  });

  test('günler önce kalmış ekran kabul edilmez', () async {
    await expectLater(
      app.items.create(_fatura, shownToday: d13),
      violates(Violation.staleScreen),
    );
  });

  test('işareti kaldırma ve geri alma özgün kaydı döndürür', () async {
    final id = await app.task('x');
    await app.items.complete(id, d15);
    final before = await app.db.select(app.db.completions).getSingle();
    app.now = app.now.add(const Duration(hours: 1));
    final undo = await app.items.uncomplete(id, d15);
    expect(await app.progress(d15), const Progress(0, 1));
    expect(await undo(), isTrue);
    expect(await app.db.select(app.db.completions).getSingle(), before);
  });

  test('çift dokunuş tek kayıt yazar', () async {
    final id = await app.task('x');
    await Future.wait([
      app.items.complete(id, d15),
      app.items.complete(id, d15),
    ]);
    expect(await app.progress(d15), const Progress(1, 1));
  });

  group('alışkanlık', () {
    Future<String> habitFrom(int daysAgo, int target) => app.addOn(
      d15.plus(-daysAgo),
      ItemDraft(title: 'h', type: ItemType.habit, weeklyTarget: target),
    );

    test('D12 günlük orana girmez', () async {
      final id = await habitFrom(0, 3);
      await app.items.complete(id, d15);
      expect(await app.progress(d15), const Progress(0, 0));
    });

    test('D18 sayı değişikliği gelecek pazartesi geçerli', () async {
      final id = await habitFrom(14, 3);
      await app.items.setWeeklyTarget(id, 6);
      final record = (await app.view(d15)).habits.single;
      expect(record.targetFor(d15.monday), 3);
      expect(record.targetFor(d15.monday.plus(7)), 6);
    });

    test('D18 ilk haftada hemen uygulanır', () async {
      final id = await habitFrom(1, 3);
      await app.items.setWeeklyTarget(id, 6);
      expect((await app.view(d15)).habits.single.targetFor(d15.monday), 6);
    });

    test('geriye dönük işaretleme seriye yansır', () async {
      final id = await habitFrom(7, 1);
      await app.items.complete(id, d14);
      await app.items.complete(id, d15.plus(-7));
      expect((await app.view(d15)).habits.single.streak(d15).current, 2);
    });

    test('arşivlenen listeden çıkar, geçmiş günde kalır', () async {
      final id = await habitFrom(7, 1);
      final undo = await app.items.archiveHabit(id);
      expect((await app.view(d15)).habits, isEmpty);
      expect((await app.view(d14)).habits, hasLength(1));
      app.goTo(d16);
      await expectLater(
        app.items.complete(id, d16),
        violates(Violation.afterArchive),
      );
      expect(await undo(), isTrue);
      expect((await app.view(d16)).habits, hasLength(1));
    });
  });
}
