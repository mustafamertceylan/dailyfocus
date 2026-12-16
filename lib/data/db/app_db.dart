import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_db.g.dart';

/// Yedek dosyasının bu uygulamaya ait olduğunu gösteren işaret ("DFoc").
const int dailyFocusApplicationId = 0x44466f63;

@DriftDatabase(include: {'schema.drift'})
class AppDb extends _$AppDb {
  AppDb(super.e);

  factory AppDb.open() => AppDb(driftDatabase(name: 'dailyfocus'));

  static const int currentSchemaVersion = 1;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement('PRAGMA application_id = $dailyFocusApplicationId');
    },
    // Şema değişince: schemaVersion artar, `dart run drift_dev make-migrations`
    // çalışır, buraya üretilen stepByStep adımları ve testi gelir. Dosya silip
    // yeniden oluşturmak çözüm değildir.
    onUpgrade: (m, from, to) =>
        throw UnsupportedError('Şema $from -> $to geçişi tanımlı değil'),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
