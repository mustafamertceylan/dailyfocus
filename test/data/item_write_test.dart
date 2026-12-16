import 'package:dailyfocus/domain/models.dart';
import 'package:dailyfocus/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  Future<String> habit({int target = 5}) => app.items.create(
    ItemDraft(title: 'h', type: ItemType.habit, weeklyTarget: target),
  );

  group('ekleme', () {
    test('varsayılanlar: görev, bugün, orta', () async {
      final item = (await app.items.find(await app.task('  Rapor  ')))!;
      expect(item.title, 'Rapor');
      expect(item.type, ItemType.task);
      expect(item.priority, Priority.medium);
      expect(item.dueDay, d15);
    });

    test('boş, boşluktan oluşan ve uzun başlık reddedilir', () async {
      for (final bad in ['', '   ', '\n\t']) {
        await expectLater(app.task(bad), violates(Violation.blankTitle));
      }
      await expectLater(app.task('ş' * 201), violates(Violation.titleTooLong));
      await app.task('ş' * 200);
    });

    test('D5 geçmiş tarihe eklenemez', () async {
      await expectLater(app.task('x', due: d14), violates(Violation.pastDate));
      await expectLater(app.goal('x', d14), violates(Violation.pastDate));
    });

    test('hedefte bitiş günü zorunlu', () async {
      await expectLater(
        app.items.create(const ItemDraft(title: 'x', type: ItemType.goal)),
        violates(Violation.dueDayRequired),
      );
    });

    test('D16, D22 alışkanlık: haftada 5, zorunlu ve tarih taşımaz', () async {
      final draft = ItemDraft(
        title: 'Kitap',
        type: ItemType.habit,
        isMandatory: true,
        dueDay: d16,
      );
      final item = (await app.items.find(await app.items.create(draft)))!;
      expect((item.isMandatory, item.dueDay), (false, null));
      final record = (await app.view(d15)).habits.single;
      expect(record.weekOf(d15, today: d15).target, 5);
    });

    test('haftalık sayı 1 ile 7 arasındadır', () async {
      for (final bad in [0, 8]) {
        await expectLater(
          habit(target: bad),
          violates(Violation.invalidWeeklyTarget),
        );
      }
    });
  });

  test('düzenleme alanları yazar, kuralları uygular', () async {
    final id = await app.task('x');
    Future<void> edit(String title) => app.items.updateDetails(
      id,
      title: title,
      description: 'ayrıntı',
      priority: Priority.high,
      isMandatory: true,
    );
    await edit('y');
    final item = (await app.items.find(id))!;
    expect(
      (item.title, item.priority, item.isMandatory),
      ('y', Priority.high, true),
    );
    await expectLater(edit(' '), violates(Violation.blankTitle));
  });

  group('silme', () {
    test('D10 yapılmamış iş silinince geçmiş oran değişmez', () async {
      final kept = await app.addOn(d14, const ItemDraft(title: 'a'));
      final deleted = await app.addOn(d14, const ItemDraft(title: 'b'));
      await app.items.complete(kept, d14);
      await app.items.delete(deleted);
      expect(await app.progress(d14), const Progress(1, 2));
      expect((await app.view(d15)).overdue, isEmpty);
      await app.items.finalizeDeletions();
      expect(await app.progress(d14), const Progress(1, 2));
    });

    test('D10 silindiği günün oranından çıkar', () async {
      await app.task('a');
      await app.items.delete(await app.task('b'));
      expect(await app.progress(d15), const Progress(0, 1));
    });

    test('D9 geri alma kaydı aynen döndürür', () async {
      final id = await app.task('Rapor');
      await app.items.complete(id, d15);
      final undo = await app.items.delete(id);
      expect(await app.items.find(id), isNull);
      expect(await undo(), isTrue);
      expect((await app.items.find(id))!.title, 'Rapor');
      expect(await app.progress(d15), const Progress(1, 1));
    });

    test('D10 süre geçince metin boşalır, artık geri alınamaz', () async {
      const draft = ItemDraft(title: 'Gizli', description: 'Ayrıntı');
      final id = await app.addOn(d14, draft);
      final undo = await app.items.delete(id);
      await app.items.finalizeDeletions([id]);
      final row = await app.db.select(app.db.items).getSingle();
      expect((row.title, row.description), ('', ''));
      expect(await undo(), isFalse);
      expect(await app.progress(d14), const Progress(0, 1));
    });

    test('geçmiş güne sayılmayan silinmiş kayıt tümüyle kalkar', () async {
      await app.items.delete(await app.task('bugün'));
      await app.items.finalizeDeletions();
      expect(await app.db.select(app.db.items).get(), isEmpty);
    });

    test('bir kaydın süresi dolunca diğerinin geri alması bozulmaz', () async {
      final a = await app.task('a');
      final b = await app.task('b');
      await app.items.delete(a);
      final undoB = await app.items.delete(b);
      await app.items.finalizeDeletions([a]);
      expect(await undoB(), isTrue);
      expect((await app.items.find(b))!.title, 'b');
    });
  });

  group('D11 tür değişimi', () {
    test('görev ve hedef arasında geçmişle de serbest', () async {
      final id = await app.addOn(d14, const ItemDraft(title: 'x'));
      await app.items.complete(id, d15);
      await app.items.changeType(id, ItemType.goal);
      expect((await app.items.find(id))!.type, ItemType.goal);
      expect(await app.progress(d14), const Progress(0, 1));
      expect(await app.progress(d15), const Progress(1, 1));
    });

    test('geçmişi olan alışkanlık göreve çevrilemez', () async {
      final id = await habit();
      await app.items.complete(id, d15);
      await expectLater(
        app.items.changeType(id, ItemType.task),
        violates(Violation.typeHasHistory),
      );
    });

    test('geçmişi olan görev alışkanlığa çevrilemez', () async {
      final done = await app.task('a');
      await app.items.complete(done, d15);
      final moved = await app.task('b');
      await app.items.moveToTomorrow([moved]);
      // Hiç dokunulmamış ama dünün oranında sayılan görev.
      final late = await app.addOn(d14, const ItemDraft(title: 'c'));
      for (final id in [done, moved, late]) {
        await expectLater(
          app.items.changeType(id, ItemType.habit),
          violates(Violation.typeHasHistory),
        );
      }
    });

    test('geçmişi olmayan kayıt iki yönde çevrilir', () async {
      final id = await app.items.create(
        const ItemDraft(title: 'x', isMandatory: true),
      );
      await app.items.changeType(id, ItemType.habit, weeklyTarget: 3);
      final record = (await app.view(d15)).habits.single;
      expect(record.weekOf(d15, today: d15).target, 3);
      expect(record.item.isMandatory, isFalse);
      await app.items.changeType(id, ItemType.goal, dueDay: d16);
      expect((await app.items.find(id))!.dueDay, d16);
      expect(await app.db.select(app.db.habitTargets).get(), isEmpty);
    });
  });
}
