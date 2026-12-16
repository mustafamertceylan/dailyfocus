import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'db/app_db.dart';

enum BackupError {
  /// SQLite dosyası değil ya da bozuk.
  unreadable,

  /// Başka bir uygulamanın veritabanı.
  notDailyFocus,

  /// Yedek, uygulamanın daha yeni bir sürümünden.
  newerVersion,
}

class BackupException implements Exception {
  const BackupException(this.error);

  final BackupError error;

  @override
  String toString() => 'BackupException(${error.name})';
}

/// Yedekteki kayıt sayıları; silinmiş olanlar sayılmaz.
class BackupContent {
  const BackupContent({
    required this.tasks,
    required this.habits,
    required this.goals,
    required this.notes,
  });

  final int tasks;
  final int habits;
  final int goals;
  final int notes;
}

/// Tek dosyalık, **şifresiz** yedek (D25).
class BackupService {
  BackupService(this._db);

  final AppDb _db;

  /// Bütün veriyi [target] dosyasına yazar. Dosya önceden var olmamalıdır.
  Future<void> export(File target) =>
      _db.customStatement('VACUUM INTO ?', [target.path]);

  /// Mevcut verinin yerine [backup] içeriğini koyar.
  ///
  /// Önce mevcut veri [safetyCopy] dosyasına yazılır. Aktarım tek işlemdir:
  /// herhangi bir adım başarısız olursa mevcut veri olduğu gibi kalır.
  Future<void> restore(File backup, {required File safetyCopy}) async {
    final dir = await Directory.systemTemp.createTemp('dailyfocus_restore');
    try {
      final copy = await backup.copy(p.join(dir.path, 'restore.sqlite'));
      _validate(copy);
      await _migrate(copy);
      await export(safetyCopy);
      await _replaceFrom(copy);
    } finally {
      await dir.delete(recursive: true);
    }
  }

  /// [backup] geçerli bir yedekse içinde ne olduğunu söyler, değilse
  /// [BackupException] atar.
  BackupContent inspect(File backup) {
    _validate(backup);
    try {
      final db = sqlite.sqlite3.open(
        backup.path,
        mode: sqlite.OpenMode.readOnly,
      );
      try {
        int count(String from) =>
            db.select('SELECT COUNT(*) FROM $from').first.values.first! as int;
        int items(String type) =>
            count("items WHERE deleted_day IS NULL AND type = '$type'");
        return BackupContent(
          tasks: items('task'),
          habits: items('habit'),
          goals: items('goal'),
          notes: count('day_notes'),
        );
      } finally {
        db.close();
      }
    } on sqlite.SqliteException {
      throw const BackupException(BackupError.unreadable);
    }
  }

  void _validate(File file) {
    final int applicationId;
    final int version;
    try {
      final db = sqlite.sqlite3.open(file.path, mode: sqlite.OpenMode.readOnly);
      try {
        final check = db.select('PRAGMA integrity_check').first.values.first;
        if (check != 'ok') throw const BackupException(BackupError.unreadable);
        applicationId =
            db.select('PRAGMA application_id').first.values.first! as int;
        version = db.userVersion;
      } finally {
        db.close();
      }
    } on sqlite.SqliteException {
      throw const BackupException(BackupError.unreadable);
    }
    if (applicationId != dailyFocusApplicationId) {
      throw const BackupException(BackupError.notDailyFocus);
    }
    if (version > AppDb.currentSchemaVersion) {
      throw const BackupException(BackupError.newerVersion);
    }
  }

  /// Eski sürüm yedeği, uygulamanın olağan migration yolundan geçirir.
  Future<void> _migrate(File file) async {
    final db = AppDb(NativeDatabase(file));
    try {
      await db.customSelect('SELECT 1').get();
    } finally {
      await db.close();
    }
  }

  Future<void> _replaceFrom(File source) async {
    // Üst tablo altlardan önce gelir; silme sırası tersidir.
    final tables = <TableInfo<Table, Object?>>[
      _db.items,
      _db.completions,
      _db.itemMoves,
      _db.habitTargets,
      _db.dayNotes,
    ];
    await _db.customStatement('ATTACH DATABASE ? AS backup', [source.path]);
    try {
      await _db.transaction(() async {
        for (final table in tables.reversed) {
          await _db.delete(table).go();
        }
        for (final table in tables) {
          final name = table.actualTableName;
          final columns = table.$columns.map((c) => c.name).join(', ');
          await _db.customUpdate(
            'INSERT INTO main.$name ($columns) '
            'SELECT $columns FROM backup.$name',
            updates: {table},
            updateKind: UpdateKind.insert,
          );
        }
      });
    } finally {
      await _db.customStatement('DETACH DATABASE backup');
    }
  }
}
