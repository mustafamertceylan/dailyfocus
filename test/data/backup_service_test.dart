import 'dart:io';

import 'package:dailyfocus/data/backup_service.dart';
import 'package:dailyfocus/domain/models.dart';
import 'package:dailyfocus/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import 'support.dart';

void main() {
  late Directory dir;
  late TestApp app;

  setUp(() {
    app = TestApp();
    dir = Directory.systemTemp.createTempSync('dailyfocus_test');
    addTearDown(() => dir.deleteSync(recursive: true));
  });

  File file(String name) => File(p.join(dir.path, name));

  Future<File> export(TestApp from, String name) async {
    await BackupService(from.db).export(file(name));
    return file(name);
  }

  Future<void> restore(TestApp to, File backup, {String safety = 'g.sqlite'}) =>
      BackupService(to.db).restore(backup, safetyCopy: file(safety));

  Future<void> fill(TestApp app) async {
    final late = await app.addOn(d14, const ItemDraft(title: 'Ödev ğüşıöç'));
    await app.items.move([late], d15);
    await app.items.complete(late, d15);
    final habit = await app.items.create(
      const ItemDraft(title: 'Kitap', type: ItemType.habit, weeklyTarget: 3),
    );
    await app.items.complete(habit, d15);
    await app.notes.save(d15, 'Not');
  }

  test('D25 yedek başka kurulumda aynı veriyi verir', () async {
    await fill(app);
    final backup = await export(app, 'yedek.sqlite');
    final other = TestApp();
    await other.task('önceki');
    await restore(other, backup);

    final view = await other.view(d15);
    expect(titles(view.tasks), ['Ödev ğüşıöç']);
    expect(await other.progress(d14), const Progress(0, 1));
    expect(view.habits.single.isDoneOn(d15), isTrue);
    expect(view.habits.single.targetFor(d15), 3);
    expect((await other.notes.watchNote(d15).first)!.content, 'Not');

    // Önceki veri güvenlik kopyasından geri gelir.
    await restore(other, file('g.sqlite'), safety: 'g2.sqlite');
    expect(titles((await other.view(d15)).tasks), ['önceki']);
  });

  test('geri yükleme açık ekranı yeniler', () async {
    await fill(app);
    final backup = await export(app, 'yedek.sqlite');
    final other = TestApp();
    final seen = expectLater(
      other.items.watchDay(d15, today: d15).map((v) => v.tasks.length),
      emitsInOrder([0, 1]),
    );
    await pumpEventQueue();
    await restore(other, backup);
    await seen;
  });

  group('geçersiz dosya mevcut veriye dokunmaz:', () {
    Future<void> rejects(File backup, Matcher error) async {
      final other = TestApp();
      await other.task('korunan');
      await expectLater(restore(other, backup), throwsA(error));
      expect(titles((await other.view(d15)).tasks), ['korunan']);
    }

    Matcher backupError(BackupError error) =>
        isA<BackupException>().having((e) => e.error, 'error', error);

    test('SQLite olmayan dosya', () async {
      final bad = file('foto.jpg')..writeAsStringSync('yedek değil ' * 99);
      await rejects(bad, backupError(BackupError.unreadable));
    });

    test('başka uygulamanın veritabanı', () async {
      sqlite3.open(file('baska.db').path)
        ..execute('CREATE TABLE t (a)')
        ..close();
      await rejects(file('baska.db'), backupError(BackupError.notDailyFocus));
    });

    test('daha yeni sürümün yedeği', () async {
      final newer = await export(app, 'yeni.sqlite');
      sqlite3.open(newer.path)
        ..userVersion = 99
        ..close();
      await rejects(newer, backupError(BackupError.newerVersion));
    });

    test('kural dışı veri içeren yedek yarım kalmaz', () async {
      await fill(app);
      final broken = await export(app, 'bozuk.sqlite');
      sqlite3.open(broken.path)
        ..execute('DROP TRIGGER trg_completion_single_insert')
        ..execute(
          "INSERT INTO completions SELECT item_id, '2026-12-13', 0 "
          'FROM item_moves',
        )
        ..close();
      await rejects(broken, anything);
    });
  });
}
