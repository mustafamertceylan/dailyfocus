import 'package:dailyfocus/domain/models.dart';
import 'package:dailyfocus/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  Future<DaySummary> summary() async => (await app.view(d15)).summary;
  Future<int> moveRows() async =>
      (await app.db.select(app.db.itemMoves).get()).length;

  test('D2 geçmişten taşınan iş o günde yapılmadı kalır', () async {
    final id = await app.addOn(d14, const ItemDraft(title: 'x'));
    await app.items.move([id], d15);
    expect(await app.progress(d14), const Progress(0, 1));
    expect(await app.progress(d15), const Progress(0, 1));
    await app.items.complete(id, d15);
    expect(await app.progress(d14), const Progress(0, 1));
    expect(await app.progress(d15), const Progress(1, 1));
  });

  test('D3 bugünden ertelenen orandan çıkar, sayısı döner', () async {
    final ids = [for (var i = 0; i < 7; i++) await app.task('$i')];
    for (final id in ids.take(3)) {
      await app.items.complete(id, d15);
    }
    await app.items.moveToTomorrow(ids.skip(3));
    expect((await summary()).progress, const Progress(3, 3));
    expect((await summary()).postponedCount, 4);
    expect((await summary()).allPostponedToNextDay, isTrue);
    // Ertesi gün bakınca da aynı.
    app.goTo(d16);
    expect((await summary()).postponedCount, 4);
    expect(await app.progress(d16), const Progress(0, 4));
  });

  test('D4 asıl gününe dönen işin erteleme kaydı silinir', () async {
    final id = await app.task('x');
    await app.items.moveToTomorrow([id]);
    await app.items.move([id], d15);
    expect((await summary()).postponedCount, 0);
    expect((await summary()).progress, const Progress(0, 1));
    expect(await moveRows(), 0);
  });

  test('ertelenen iş yeniden taşınınca özet son günü gösterir', () async {
    final id = await app.task('x');
    await app.items.moveToTomorrow([id]);
    await app.items.move([id], d15.plus(5));
    expect((await summary()).postponedTo, [d15.plus(5)]);
    expect((await summary()).allPostponedToNextDay, isFalse);
  });

  test('ertelenip yine bugün yapılan iş ertelenmiş sayılmaz', () async {
    final id = await app.task('x');
    await app.items.moveToTomorrow([id]);
    await app.items.complete(id, d15);
    expect((await summary()).postponedCount, 0);
    expect((await summary()).progress, const Progress(1, 1));
  });

  test('gelecekteki işin tarihini değiştirmek kayıt bırakmaz', () async {
    final id = await app.task('x', due: d16);
    await app.items.move([id], d15.plus(5));
    expect(await moveRows(), 0);
  });

  test('D5 geçmişe taşıma reddedilir, tamamlananın tarihi kilitli', () async {
    final id = await app.task('x');
    await expectLater(app.items.move([id], d14), violates(Violation.pastDate));
    await app.items.complete(id, d15);
    await expectLater(
      app.items.move([id], d16),
      violates(Violation.completedDateLocked),
    );
  });

  test('alışkanlık taşınamaz', () async {
    final id = await app.items.create(
      const ItemDraft(title: 'h', type: ItemType.habit),
    );
    await expectLater(app.items.move([id], d16), violates(Violation.wrongType));
  });

  test(
    'D20 süresi geçen hedef uzatılınca geçmiş gün kaçırılmış kalır',
    () async {
      final id = await app.addOn(
        d13,
        ItemDraft(title: 'h', type: ItemType.goal, dueDay: d14),
      );
      await app.items.move([id], d15.plus(30));
      expect(await app.progress(d14), const Progress(0, 1));
      expect(await app.progress(d15), const Progress(0, 0));
    },
  );

  test('toplu taşıma birlikte olur ya da hiç olmaz', () async {
    final open = await app.task('açık');
    final done = await app.task('bitti');
    await app.items.complete(done, d15);
    await expectLater(
      app.items.moveToTomorrow([open, done]),
      violates(Violation.completedDateLocked),
    );
    expect((await app.items.find(open))!.dueDay, d15);
  });

  test('toplu taşıma birlikte geri alınır', () async {
    final late = await app.addOn(d14, const ItemDraft(title: 'a'));
    final now = await app.task('b');
    final undo = await app.items.moveToTomorrow([late, now]);
    expect(await undo(), isTrue);
    expect((await app.items.find(late))!.dueDay, d14);
    expect((await app.items.find(now))!.dueDay, d15);
    expect(await moveRows(), 0);
  });

  test('kayıtlardan biri değiştiyse geri alma hiçbirini bozmaz', () async {
    final a = await app.task('a');
    final b = await app.task('b');
    final undo = await app.items.moveToTomorrow([a, b]);
    await app.items.complete(b, d15);
    expect(await undo(), isFalse);
    expect((await app.items.find(a))!.dueDay, d16);
  });

  test(
    'D3 geçmişten kalan iş ileri alınınca bugünün özetinde sayılır',
    () async {
      final app = TestApp();
      final id = await app.addOn(d14, const ItemDraft(title: 'Fatura'));
      final undo = await app.items.moveToTomorrow([id]);
      expect((await app.view(d15)).summary.postponedCount, 1);
      expect(await app.progress(d15), const Progress(0, 0));
      expect(await app.progress(d14), const Progress(0, 1));
      await undo();
      expect((await app.view(d15)).summary.postponedCount, 0);
      expect((await app.view(d15)).overdue.length, 1);
    },
  );
}
