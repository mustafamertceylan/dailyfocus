import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'app_db.steps.dart';

part 'app_db.g.dart';

/// Yedek dosyasının bu uygulamaya ait olduğunu gösteren işaret ("DFoc").
const int dailyFocusApplicationId = 0x44466f63;

@DriftDatabase(include: {'schema.drift'})
class AppDb extends _$AppDb {
  AppDb(super.e);

  factory AppDb.open() => AppDb(driftDatabase(name: 'dailyfocus'));

  static const int currentSchemaVersion = 2;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement('PRAGMA application_id = $dailyFocusApplicationId');
    },
    // Şema değişince currentSchemaVersion artar, CLAUDE.md'deki üç drift_dev
    // komutu çalışır, _upgrade'e adım ve teste eski sürüm eklenir. Dosya silip
    // yeniden oluşturmak çözüm değildir.
    onUpgrade: (m, from, to) {
      if (from > to) {
        throw UnsupportedError('Şema $from -> $to geçişi tanımlı değil');
      }
      return _upgrade(m, from, to);
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

final OnUpgrade _upgrade = stepByStep(
  from1To2: (m, schema) => m.addColumn(schema.items, schema.items.line),
);
