import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/day.dart';
import '../domain/day_clock.dart';
import '../domain/habit.dart';
import '../domain/models.dart';
import '../domain/plan.dart';
import '../domain/views.dart';
import 'db/app_db.dart';

/// İşlemi geri alır. Kayıt bu arada değiştiği için geri alınamazsa false döner.
typedef Undo = Future<bool> Function();

/// Görev, alışkanlık ve hedeflerin tek yazma ve okuma yolu.
///
/// `shownToday`, ekranda "Bugün" olarak gösterilen gündür. Gece yarısında ekran
/// henüz yenilenmemiş olabilir; işlem kullanıcının gördüğü güne göre yapılır
/// (D8). Verilmezse saatin bugünü geçerlidir.
class ItemRepository {
  ItemRepository(this._db, this._clock, {String Function()? newId})
    : _newId = newId ?? const Uuid().v4;

  final AppDb _db;
  final DayClock _clock;
  final String Function() _newId;

  // ---- Okuma ----

  Future<DayView> dayView(Day day, {required Day today}) async => DayView.of(
    day: day,
    today: today,
    plans: await _plans(day, day, withOpen: day == today),
    habits: await _habits(),
  );

  Future<WeekView> weekView(Day anyDay, {required Day today}) async {
    final week = anyDay.monday;
    return WeekView.of(
      week: week,
      today: today,
      plans: await _plans(week, week.plus(6), withOpen: false),
      habits: await _habits(),
    );
  }

  Stream<DayView> watchDay(Day day, {required Day today}) =>
      _watch(() => dayView(day, today: today));

  Stream<WeekView> watchWeek(Day anyDay, {required Day today}) =>
      _watch(() => weekView(anyDay, today: today));

  /// Ayrıntı ekranı için görev ya da hedef; silinmişse null.
  Stream<PlanRecord?> watchPlan(String id) => _watch(() async {
    final item = await find(id);
    if (item == null || item.type.isHabit) return null;
    final done = await _completions(id);
    return PlanRecord(
      item,
      completedDay: done.isEmpty ? null : Day.parse(done.first.day),
    );
  });

  /// Ayrıntı ekranı için alışkanlık; silinmişse null.
  Stream<HabitRecord?> watchHabit(String id) => _watch(() async {
    for (final habit in await _habits()) {
      if (habit.item.id == id) return habit;
    }
    return null;
  });

  /// Silinmemiş kayıt; yoksa null.
  Future<Item?> find(String id) async {
    final row = await (_db.select(
      _db.items,
    )..where((i) => i.id.equals(id) & i.deletedDay.isNull())).getSingleOrNull();
    return row == null ? null : _toItem(row);
  }

  // ---- Ekleme ve düzenleme ----

  Future<String> create(ItemDraft draft, {Day? shownToday}) =>
      _db.transaction(() async {
        final today = _shownToday(shownToday);
        final title = _validTitle(draft.title);
        final habit = draft.type.isHabit;
        if (habit) _checkWeeklyTarget(draft.weeklyTarget);
        final due = habit
            ? null
            : _validDueDay(draft.type, draft.dueDay, today: today);
        final id = _newId();
        final now = _nowMillis;
        await _db
            .into(_db.items)
            .insert(
              ItemsCompanion.insert(
                id: id,
                type: draft.type.name,
                title: title,
                description: Value(draft.description.trim()),
                priority: Value(draft.priority.value),
                isMandatory: Value(!habit && draft.isMandatory ? 1 : 0),
                dueDay: Value(due?.iso),
                startDay: today.iso,
                createdAt: now,
                updatedAt: now,
                line: Value(habit ? null : draft.line),
              ),
            );
        if (habit) await _putTarget(id, today.monday, draft.weeklyTarget);
        return id;
      });

  Future<void> updateDetails(
    String id, {
    required String title,
    required String description,
    required Priority priority,
    required bool isMandatory,
  }) => _db.transaction(() async {
    final item = await _require(id);
    await _updateItem(
      id,
      ItemsCompanion(
        title: Value(_validTitle(title)),
        description: Value(description.trim()),
        priority: Value(priority.value),
        isMandatory: Value(!item.type.isHabit && isMandatory ? 1 : 0),
      ),
    );
  });

  /// Görev ile hedef arasında serbesttir. Alışkanlığa ya da alışkanlıktan
  /// geçiş yalnız geçmişi olmayan kayıtta yapılır (D11).
  Future<void> changeType(
    String id,
    ItemType type, {
    Day? dueDay,
    int weeklyTarget = defaultWeeklyTarget,
    Day? shownToday,
  }) => _db.transaction(() async {
    final today = _shownToday(shownToday);
    final item = await _require(id);
    if (item.type == type) return;
    if (!item.type.isHabit && !type.isHabit) {
      await _updateItem(id, ItemsCompanion(type: Value(type.name)));
      return;
    }
    if (item.archivedDay != null || await _hasHistory(item, today)) {
      throw const RuleException(Violation.typeHasHistory);
    }
    if (type.isHabit) {
      _checkWeeklyTarget(weeklyTarget);
      await _updateItem(
        id,
        ItemsCompanion(
          type: Value(type.name),
          dueDay: const Value(null),
          isMandatory: const Value(0),
          startDay: Value(today.iso),
          line: const Value(null),
        ),
      );
      await _putTarget(id, today.monday, weeklyTarget);
    } else {
      final due = _validDueDay(type, dueDay, today: today);
      await _deleteTargets(id);
      await _updateItem(
        id,
        ItemsCompanion(
          type: Value(type.name),
          dueDay: Value(due.iso),
          startDay: Value(today.iso),
        ),
      );
    }
  });

  /// İlk haftada hemen, sonra gelecek pazartesi geçerli olur (D18).
  Future<void> setWeeklyTarget(String id, int target, {Day? shownToday}) =>
      _db.transaction(() async {
        _checkWeeklyTarget(target);
        final today = _shownToday(shownToday);
        final habit = await _requireHabit(id);
        await _putTarget(
          id,
          targetChangeWeek(startDay: habit.startDay, today: today),
          target,
        );
        await _touch(id);
      });

  // ---- Tamamlama ----

  /// Kaydı [day] gününde yapılmış sayar. Gecikenler ekranda görünen bugünü,
  /// geçmiş gün görünümü o günü verir (D6).
  ///
  /// Başka günde tamamlanmış görev ya da hedefte tamamlama [day] gününe
  /// düzeltilir; tek kayıt iki güne sayılmaz.
  Future<Undo> complete(String id, Day day) => _db.transaction(() async {
    final item = await _require(id);
    if (day > _clock.today) {
      throw const RuleException(Violation.futureCompletion);
    }
    if (day < item.startDay) throw const RuleException(Violation.beforeStart);
    if (item.archivedDay != null && day > item.archivedDay!) {
      throw const RuleException(Violation.afterArchive);
    }
    final previous = await _completions(
      id,
      day: item.type.isHabit ? day : null,
    );
    if (previous.any((row) => row.day == day.iso)) return _nothingToUndo;
    await _deleteCompletions(previous);
    await _insertCompletion(
      CompletionRow(itemId: id, day: day.iso, completedAt: _nowMillis),
    );
    return () => _db.transaction(() async {
      if (await find(id) == null) return false;
      final current = await _completions(id, day: day);
      if (current.isEmpty) return false;
      await _deleteCompletions(current);
      for (final row in previous) {
        await _insertCompletion(row);
      }
      return true;
    });
  });

  Future<Undo> uncomplete(String id, Day day) => _db.transaction(() async {
    final item = await _require(id);
    final removed = await _completions(id, day: day);
    if (removed.isEmpty) return _nothingToUndo;
    await _deleteCompletions(removed);
    return () => _db.transaction(() async {
      if (await find(id) == null) return false;
      final existing = await _completions(
        id,
        day: item.type.isHabit ? day : null,
      );
      if (existing.isNotEmpty) return false;
      await _insertCompletion(removed.single);
      return true;
    });
  });

  // ---- Taşıma ----

  /// Görev ve hedefleri [to] gününe alır; hepsi birlikte taşınır ve geri alınır.
  Future<Undo> move(Iterable<String> ids, Day to, {Day? shownToday}) =>
      _db.transaction(() async {
        final today = _shownToday(shownToday);
        if (to < today) throw const RuleException(Violation.pastDate);
        final undos = [
          for (final id in ids.toSet()) await _moveOne(id, to, today),
        ];
        return () => _undoAll(undos);
      });

  /// "Yarın" seçili günün değil, görünen bugünün ertesidir (D4).
  Future<Undo> moveToTomorrow(Iterable<String> ids, {Day? shownToday}) =>
      move(ids, _shownToday(shownToday).next, shownToday: shownToday);

  Future<Undo> _moveOne(String id, Day to, Day today) async {
    final item = await _require(id);
    final from = item.dueDay;
    if (from == null) throw const RuleException(Violation.wrongType);
    if ((await _completions(id)).isNotEmpty) {
      throw const RuleException(Violation.completedDateLocked);
    }
    if (from == to) return _nothingToUndo;

    final before = await _moves(id);
    if (from <= today) {
      await _putMove(
        ItemMoveRow(
          itemId: id,
          day: from.iso,
          kind: (from < today ? MoveKind.missed : MoveKind.postponed).name,
          movedTo: to.iso,
        ),
      );
    }
    // Geçmişten kalan iş bugünün listesindeydi; ileri alınırsa bugünün
    // özetindeki "taşındı" sayısına da girer.
    if (from < today && to > today) {
      await _putMove(
        ItemMoveRow(
          itemId: id,
          day: today.iso,
          kind: MoveKind.postponed.name,
          movedTo: to.iso,
        ),
      );
    }
    // Asıl gününe dönen işin o günkü taşıma kaydı kalmaz (D4).
    await (_db.delete(
      _db.itemMoves,
    )..where((m) => m.itemId.equals(id) & m.day.equals(to.iso))).go();
    if (from > today) {
      // Bugün ertelenip yeniden taşınan işin özeti son hedef günü göstersin.
      await (_db.update(_db.itemMoves)
            ..where((m) => m.itemId.equals(id) & m.day.equals(today.iso)))
          .write(ItemMovesCompanion(movedTo: Value(to.iso)));
    }
    // Yeni günün sayfasında ilk boş satıra geçer.
    await _updateItem(
      id,
      ItemsCompanion(dueDay: Value(to.iso), line: const Value(null)),
    );

    return () async {
      final current = await find(id);
      if (current?.dueDay != to || (await _completions(id)).isNotEmpty) {
        return false;
      }
      await (_db.delete(_db.itemMoves)..where((m) => m.itemId.equals(id))).go();
      for (final row in before) {
        await _putMove(row);
      }
      await _updateItem(
        id,
        ItemsCompanion(dueDay: Value(from.iso), line: Value(item.line)),
      );
      return true;
    };
  }

  // ---- Silme ve arşivleme ----

  /// Kaydı listelerden çıkarır; önceki günlerin oranı değişmez (D10).
  Future<Undo> delete(String id, {Day? shownToday}) =>
      _db.transaction(() async {
        await _require(id);
        await _updateItem(
          id,
          ItemsCompanion(deletedDay: Value(_shownToday(shownToday).iso)),
        );
        return () => _db.transaction(() async {
          final row = await _row(id);
          if (row?.deletedDay == null || row!.title.isEmpty) return false;
          await _updateItem(id, const ItemsCompanion(deletedDay: Value(null)));
          return true;
        });
      });

  /// Silinenlerin metnini boşaltır, hiçbir geçmiş güne sayılmayanı tümüyle
  /// kaldırır. "Geri al" süresi dolan kaydın kimliğiyle, uygulama açılışında
  /// ise kimliksiz (hepsi için) çağrılır.
  Future<void> finalizeDeletions([Iterable<String>? ids]) => _db.transaction(
    () async {
      final query = _db.select(_db.items)
        ..where((i) => i.deletedDay.isNotNull() & i.title.isNotValue(''));
      if (ids != null) query.where((i) => i.id.isIn(ids));
      final rows = await query.get();
      for (final row in rows) {
        if (await _countsBeforeDeletion(_toItem(row))) {
          await _updateItem(
            row.id,
            const ItemsCompanion(title: Value(''), description: Value('')),
          );
        } else {
          await (_db.delete(_db.items)..where((i) => i.id.equals(row.id))).go();
        }
      }
    },
  );

  /// Alışkanlığı bırakır: listeden çıkar, geçmişi kalır.
  Future<Undo> archiveHabit(String id, {Day? shownToday}) =>
      _db.transaction(() async {
        final habit = await _requireHabit(id);
        if (habit.archivedDay != null) return _nothingToUndo;
        final day = _shownToday(shownToday);
        await _updateItem(id, ItemsCompanion(archivedDay: Value(day.iso)));
        return () => _db.transaction(() async {
          if ((await find(id))?.archivedDay != day) return false;
          await _updateItem(id, const ItemsCompanion(archivedDay: Value(null)));
          return true;
        });
      });

  /// Bırakılmış alışkanlığı listeye geri alır.
  Future<void> resumeHabit(String id) => _db.transaction(() async {
    await _requireHabit(id);
    await _updateItem(id, const ItemsCompanion(archivedDay: Value(null)));
  });

  // ---- Kurallar ----

  Day _shownToday(Day? shown) {
    final today = _clock.today;
    if (shown == null) return today;
    if (shown > today || shown < today.plus(-1)) {
      throw const RuleException(Violation.staleScreen);
    }
    return shown;
  }

  String _validTitle(String raw) {
    final title = raw.trim();
    if (title.isEmpty) throw const RuleException(Violation.blankTitle);
    if (title.runes.length > maxTitleLength) {
      throw const RuleException(Violation.titleTooLong);
    }
    return title;
  }

  Day _validDueDay(ItemType type, Day? due, {required Day today}) {
    if (due == null) {
      if (type == ItemType.goal) {
        throw const RuleException(Violation.dueDayRequired);
      }
      return today;
    }
    if (due < today) throw const RuleException(Violation.pastDate);
    return due;
  }

  void _checkWeeklyTarget(int target) {
    if (target < 1 || target > 7) {
      throw const RuleException(Violation.invalidWeeklyTarget);
    }
  }

  /// Günü geçmiş görev, hiç işlem görmemiş olsa da o günün oranında sayılır;
  /// alışkanlığa çevrilirse geçmiş değişirdi.
  Future<bool> _hasHistory(Item item, Day today) async =>
      (item.dueDay != null && item.dueDay! < today) ||
      (await _completions(item.id)).isNotEmpty ||
      (await _moves(item.id)).isNotEmpty;

  Future<bool> _countsBeforeDeletion(Item item) async {
    if (item.type.isHabit) return false;
    final deleted = item.deletedDay!;
    if (item.dueDay! < deleted) return true;
    final days = [
      ...(await _completions(item.id)).map((row) => row.day),
      ...(await _moves(item.id)).map((row) => row.day),
    ];
    return days.any((day) => Day.parse(day) < deleted);
  }

  Future<Item> _require(String id) async =>
      await find(id) ?? (throw const RuleException(Violation.notFound));

  Future<Item> _requireHabit(String id) async {
    final item = await _require(id);
    if (!item.type.isHabit) throw const RuleException(Violation.wrongType);
    return item;
  }

  // ---- Veritabanı ----

  int get _nowMillis => _clock.now.millisecondsSinceEpoch;

  Stream<T> _watch<T>(Future<T> Function() load) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          _db.items,
          _db.completions,
          _db.itemMoves,
          _db.habitTargets,
        },
      )
      .watch()
      .asyncMap((_) => load());

  Future<List<PlanRecord>> _plans(Day from, Day to, {required bool withOpen}) =>
      _db.transaction(() async {
        final rows = await _db.plansInRange(from.iso, to.iso, withOpen).get();
        final moves = <String, Map<Day, Move>>{};
        final moveRows = await (_db.select(
          _db.itemMoves,
        )..where((m) => m.day.isBetweenValues(from.iso, to.iso))).get();
        for (final row in moveRows) {
          (moves[row.itemId] ??= {})[Day.parse(row.day)] = Move(
            MoveKind.values.byName(row.kind),
            Day.parse(row.movedTo),
          );
        }
        return [
          for (final row in rows)
            PlanRecord(
              _toItem(row.i),
              completedDay: _dayOrNull(row.completedDay),
              moves: moves[row.i.id] ?? const {},
            ),
        ];
      });

  Future<List<HabitRecord>> _habits() => _db.transaction(() async {
    final habits =
        await (_db.select(_db.items)
              ..where(
                (i) =>
                    i.type.equals(ItemType.habit.name) & i.deletedDay.isNull(),
              )
              ..orderBy([
                (i) => OrderingTerm.desc(i.priority),
                (i) => OrderingTerm.asc(i.createdAt),
                (i) => OrderingTerm.asc(i.id),
              ]))
            .get();
    final ids = [for (final habit in habits) habit.id];
    final done = <String, Set<Day>>{};
    for (final row in await (_db.select(
      _db.completions,
    )..where((c) => c.itemId.isIn(ids))).get()) {
      (done[row.itemId] ??= {}).add(Day.parse(row.day));
    }
    final targets = <String, Map<Day, int>>{};
    for (final row in await _db.select(_db.habitTargets).get()) {
      (targets[row.habitId] ??= {})[Day.parse(row.fromWeek)] = row.weeklyTarget;
    }
    return [
      for (final habit in habits)
        HabitRecord(
          _toItem(habit),
          doneDays: done[habit.id] ?? const {},
          targets: targets[habit.id]!,
        ),
    ];
  });

  Future<ItemRow?> _row(String id) =>
      (_db.select(_db.items)..where((i) => i.id.equals(id))).getSingleOrNull();

  Future<List<CompletionRow>> _completions(String id, {Day? day}) {
    final query = _db.select(_db.completions)
      ..where((c) => c.itemId.equals(id));
    if (day != null) query.where((c) => c.day.equals(day.iso));
    return query.get();
  }

  Future<List<ItemMoveRow>> _moves(String id) =>
      (_db.select(_db.itemMoves)..where((m) => m.itemId.equals(id))).get();

  Future<void> _insertCompletion(CompletionRow row) =>
      _db.into(_db.completions).insert(row);

  Future<void> _deleteCompletions(List<CompletionRow> rows) async {
    for (final row in rows) {
      await (_db.delete(_db.completions)
            ..where((c) => c.itemId.equals(row.itemId) & c.day.equals(row.day)))
          .go();
    }
  }

  Future<void> _putMove(ItemMoveRow row) =>
      _db.into(_db.itemMoves).insertOnConflictUpdate(row);

  Future<void> _putTarget(String id, Day week, int target) => _db
      .into(_db.habitTargets)
      .insertOnConflictUpdate(
        HabitTargetRow(habitId: id, fromWeek: week.iso, weeklyTarget: target),
      );

  Future<void> _deleteTargets(String id) =>
      (_db.delete(_db.habitTargets)..where((t) => t.habitId.equals(id))).go();

  Future<void> _touch(String id) => _updateItem(id, const ItemsCompanion());

  Future<void> _updateItem(String id, ItemsCompanion changes) =>
      (_db.update(_db.items)..where((i) => i.id.equals(id))).write(
        changes.copyWith(updatedAt: Value(_nowMillis)),
      );

  /// Ya hepsi geri alınır ya hiçbiri.
  Future<bool> _undoAll(List<Undo> undos) async {
    try {
      await _db.transaction(() async {
        for (final undo in undos) {
          if (!await undo()) throw const _UndoFailed();
        }
      });
      return true;
    } on _UndoFailed {
      return false;
    }
  }
}

class _UndoFailed implements Exception {
  const _UndoFailed();
}

Future<bool> _nothingToUndo() async => true;

Day? _dayOrNull(String? iso) => iso == null ? null : Day.parse(iso);

Item _toItem(ItemRow row) => Item(
  id: row.id,
  type: ItemType.values.byName(row.type),
  title: row.title,
  description: row.description,
  priority: Priority.fromValue(row.priority),
  isMandatory: row.isMandatory == 1,
  dueDay: _dayOrNull(row.dueDay),
  startDay: Day.parse(row.startDay),
  archivedDay: _dayOrNull(row.archivedDay),
  deletedDay: _dayOrNull(row.deletedDay),
  createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAt),
  line: row.line,
);
