import 'package:clock/clock.dart';
import 'package:dailyfocus/data/db/app_db.dart';
import 'package:dailyfocus/data/item_repository.dart';
import 'package:dailyfocus/data/note_repository.dart';
import 'package:dailyfocus/domain/day.dart';
import 'package:dailyfocus/domain/day_clock.dart';
import 'package:dailyfocus/domain/models.dart';
import 'package:dailyfocus/domain/plan.dart';
import 'package:dailyfocus/domain/views.dart';
import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Salı. Haftası 14–20 Aralık.
final d15 = Day(2026, 12, 15);
final d13 = d15.plus(-2);
final d14 = d15.plus(-1);
final d16 = d15.plus(1);

/// Saati testin elinde olan bellek içi uygulama verisi.
class TestApp {
  TestApp() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(db.close);
  }

  DateTime now = DateTime(2026, 12, 15, 10);
  final db = AppDb(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  late final clock = DayClock(Clock(() => now));
  late final items = ItemRepository(db, clock);
  late final notes = NoteRepository(db, clock);

  Day get today => clock.today;

  /// Saati [day] gününün sabahına alır.
  void goTo(Day day) => now = DateTime(day.year, day.month, day.date, 10);

  /// Kaydı [on] gününde eklenmiş gibi oluşturur, sonra saati geri getirir.
  Future<String> addOn(Day on, ItemDraft draft) async {
    final before = now;
    goTo(on);
    final id = await items.create(draft);
    now = before;
    return id;
  }

  Future<String> task(String title, {Day? due}) =>
      items.create(ItemDraft(title: title, dueDay: due));

  Future<String> goal(String title, Day due) =>
      items.create(ItemDraft(title: title, type: ItemType.goal, dueDay: due));

  Future<DayView> view(Day day) => items.dayView(day, today: today);

  Future<Progress> progress(Day day) async =>
      (await view(day)).summary.progress;
}

Matcher violates(Violation violation) => throwsA(
  isA<RuleException>().having((e) => e.violation, 'violation', violation),
);

List<String> titles(Iterable<PlanRecord> records) => [
  for (final record in records) record.item.title,
];
