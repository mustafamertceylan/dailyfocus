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
