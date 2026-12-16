import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import 'support.dart';

/// Repository atlansa da veritabanının kendisinin koruduğu kurallar.
void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  Future<void> sql(String statement) => app.db.customStatement(statement);
  Future<void> rejected(Future<void> action) =>
      expectLater(action, throwsA(isA<SqliteException>()));

  Future<void> item(String id, String type, String? due, {String title = 'x'}) {
    final dueSql = due == null ? 'NULL' : "'$due'";
    return sql(
      'INSERT INTO items (id, type, title, due_day, start_day, created_at, '
      "updated_at) VALUES ('$id', '$type', '$title', $dueSql, '2026-12-01', "
      '0, 0)',
    );
  }

  Future<void> done(String id, String day) =>
      sql("INSERT INTO completions VALUES ('$id', '$day', 0)");
  Future<void> moved(String id, String from, String to) =>
      sql("INSERT INTO item_moves VALUES ('$id', '$from', 'missed', '$to')");
  Future<void> target(String id, String week) =>
      sql("INSERT INTO habit_targets VALUES ('$id', '$week', 3)");

  test('tür ve tarih uyumu', () async {
    await rejected(item('h', 'habit', '2026-12-15'));
    await rejected(item('g', 'goal', null));
    await rejected(item('t', 'task', '15.12.2026'));
    await rejected(item('t', 'not', '2026-12-15'));
  });

  test('boş başlık yalnız silinmiş kayıtta olabilir', () async {
    await rejected(item('a', 'task', '2026-12-15', title: ' '));
    await item('a', 'task', '2026-12-15');
    await rejected(sql("UPDATE items SET title = ''"));
    await sql("UPDATE items SET title = '', deleted_day = '2026-12-15'");
  });

  test('görev INSERT ve UPDATE ile de ikinci kez tamamlanamaz', () async {
    await item('a', 'task', '2026-12-15');
    await item('b', 'task', '2026-12-15');
    await done('a', '2026-12-15');
    await rejected(done('a', '2026-12-16'));
    await done('b', '2026-12-16');
    await rejected(
      sql("UPDATE completions SET item_id = 'a' WHERE item_id = 'b'"),
    );
    // Aynı kaydın günü düzeltilebilir.
    await sql("UPDATE completions SET day = '2026-12-14' WHERE item_id = 'a'");
  });

  test('D11 geçmişi olan kayıt UPDATE ile de çevrilemez', () async {
    await item('t', 'task', '2026-12-15');
    await done('t', '2026-12-15');
    await rejected(sql("UPDATE items SET type = 'habit', due_day = NULL"));
    await sql("UPDATE items SET type = 'goal'");
    await item('h', 'habit', null);
    await done('h', '2026-12-15');
    await rejected(
      sql(
        "UPDATE items SET type = 'task', due_day = '2026-12-15' "
        "WHERE id = 'h'",
      ),
    );
  });

  test('D5 tamamlanmış kaydın tarihi kilitli', () async {
    await item('t', 'task', '2026-12-15');
    await done('t', '2026-12-15');
    await rejected(sql("UPDATE items SET due_day = '2026-12-16'"));
  });

  test('taşıma ve haftalık sayı yalnız kendi türünde', () async {
    await item('t', 'task', '2026-12-15');
    await item('h', 'habit', null);
    await rejected(moved('h', '2026-12-15', '2026-12-16'));
    await rejected(moved('t', '2026-12-15', '2026-12-14'));
    await moved('t', '2026-12-15', '2026-12-16');
    await rejected(target('t', '2026-12-14'));
    await rejected(target('h', '2026-12-15'));
    await target('h', '2026-12-14');
  });

  test('kayıt silinince bağlı satırlar kalmaz', () async {
    await item('t', 'task', '2026-12-15');
    await done('t', '2026-12-15');
    await sql('DELETE FROM items');
    expect(await app.db.select(app.db.completions).get(), isEmpty);
  });
}
