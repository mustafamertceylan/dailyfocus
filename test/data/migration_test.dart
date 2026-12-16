import 'dart:io';

import 'package:dailyfocus/data/db/app_db.dart';
import 'package:dailyfocus/data/item_repository.dart';
import 'package:dailyfocus/domain/day_clock.dart';
import 'package:dailyfocus/domain/models.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' show sqlite3;

import 'generated/schema.dart';

void main() {
  setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('şema, sürümünün kayıtlı dökümüyle aynıdır', () async {
    // Sürüm artırılmadan şema değişirse burası kırılır.
    final verifier = SchemaVerifier(GeneratedHelper());
    final db = AppDb(NativeDatabase.memory());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, AppDb.currentSchemaVersion);
  });

  test('1. sürümün kayıtları geçişte aynen kalır', () async {
    final verifier = SchemaVerifier(GeneratedHelper());
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase
      ..execute(
        'INSERT INTO items (id, type, title, description, priority, '
        'is_mandatory, due_day, start_day, created_at, updated_at) VALUES '
        "('t', 'task', 'Fatura', 'not', 3, 1, '2026-12-15', '2026-12-14', 5, 6), "
        "('h', 'habit', 'Yürüyüş', '', 2, 0, NULL, '2026-12-14', 7, 8)",
      )
      ..execute("INSERT INTO completions VALUES ('h', '2026-12-15', 9)")
      ..execute("INSERT INTO habit_targets VALUES ('h', '2026-12-14', 3)")
      ..execute("INSERT INTO day_notes VALUES ('2026-12-15', 'Not', 1, 2)");
    final db = AppDb(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 2);

    final task = (await ItemRepository(db, DayClock()).find('t'))!;
    expect(task.title, 'Fatura');
    expect(task.description, 'not');
    expect(task.priority, Priority.high);
    expect(task.isMandatory, isTrue);
    expect(task.dueDay!.iso, '2026-12-15');
    expect(task.line, isNull);
    expect((await db.select(db.completions).get()).single.itemId, 'h');
    expect((await db.select(db.habitTargets).get()).single.weeklyTarget, 3);
    expect((await db.select(db.dayNotes).get()).single.content, 'Not');
  });

  group('dosyadaki veri', () {
    late File file;

    setUp(() {
      final dir = Directory.systemTemp.createTempSync('dailyfocus_db');
      addTearDown(() => dir.deleteSync(recursive: true));
      file = File(p.join(dir.path, 'dailyfocus.sqlite'));
    });

    Future<String> create() async {
      final db = AppDb(NativeDatabase(file));
      final id = await ItemRepository(
        db,
        DayClock(),
      ).create(const ItemDraft(title: 'Kalıcı'));
      await db.close();
      return id;
    }

    test('kapatıp açınca durur', () async {
      final id = await create();
      final db = AppDb(NativeDatabase(file));
      addTearDown(db.close);
      final item = await ItemRepository(db, DayClock()).find(id);
      expect(item!.title, 'Kalıcı');
    });

    test('K3 tanımsız sürüm geçişi hata verir, veriyi silmez', () async {
      await create();
      sqlite3.open(file.path)
        ..userVersion = 99
        ..close();
      final db = AppDb(NativeDatabase(file));
      await expectLater(db.select(db.items).get(), throwsA(anything));
      await db.close();
      final raw = sqlite3.open(file.path);
      addTearDown(raw.close);
      expect(raw.select('SELECT title FROM items').single['title'], 'Kalıcı');
    });
  });
}
