import 'package:drift/drift.dart';

import '../domain/day.dart';
import '../domain/day_clock.dart';
import '../domain/models.dart';
import 'db/app_db.dart';

class DayNote {
  const DayNote({required this.day, required this.content});

  final Day day;
  final String content;
}

/// Günde tek not (D24).
class NoteRepository {
  NoteRepository(this._db, this._clock);

  final AppDb _db;
  final DayClock _clock;

  Stream<DayNote?> watchNote(Day day) =>
      (_db.select(_db.dayNotes)..where((n) => n.day.equals(day.iso)))
          .watchSingleOrNull()
          .map((row) => row == null ? null : _toNote(row));

  /// Yeniden eskiye bütün notlar.
  Stream<List<DayNote>> watchAll() =>
      (_db.select(_db.dayNotes)..orderBy([(n) => OrderingTerm.desc(n.day)]))
          .watch()
          .map((rows) => rows.map(_toNote).toList());

  /// O günün notunu yazar; boş metin notu kaldırır.
  Future<void> save(Day day, String content) async {
    if (day > _clock.today) throw const RuleException(Violation.futureNote);
    if (content.trim().isEmpty) {
      await (_db.delete(
        _db.dayNotes,
      )..where((n) => n.day.equals(day.iso))).go();
      return;
    }
    final now = _clock.now.millisecondsSinceEpoch;
    await _db
        .into(_db.dayNotes)
        .insert(
          DayNotesCompanion.insert(
            day: day.iso,
            content: content,
            createdAt: now,
            updatedAt: now,
          ),
          onConflict: DoUpdate(
            (_) => DayNotesCompanion(
              content: Value(content),
              updatedAt: Value(now),
            ),
          ),
        );
  }

  /// Silinen notu geri getirir; o güne yeni not yazıldıysa dokunmaz.
  Future<bool> restore(Day day, String content) => _db.transaction(() async {
    final existing = await (_db.select(
      _db.dayNotes,
    )..where((n) => n.day.equals(day.iso))).get();
    if (existing.isNotEmpty) return false;
    await save(day, content);
    return true;
  });

  DayNote _toNote(DayNoteRow row) =>
      DayNote(day: Day.parse(row.day), content: row.content);
}
