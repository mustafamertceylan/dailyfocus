import 'package:dailyfocus/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  test('D24 günde tek not: ikinci kayıt ilkini günceller', () async {
    await app.notes.save(d15, 'ilk');
    await app.notes.save(d15, 'son');
    expect((await app.notes.watchAll().first).single.content, 'son');
  });

  test('D24 gelecek güne not yazılmaz, geçmişe yazılır', () async {
    await expectLater(app.notes.save(d16, 'x'), violates(Violation.futureNote));
    await app.notes.save(d14, 'dün');
    expect((await app.notes.watchNote(d14).first)!.content, 'dün');
  });

  test('defter yeniden eskiye sıralanır', () async {
    await app.notes.save(d13, 'a');
    await app.notes.save(d15, 'b');
    await app.notes.save(d14, 'c');
    final all = await app.notes.watchAll().first;
    expect(all.map((note) => note.day), [d15, d14, d13]);
  });

  test('boş metin notu kaldırır', () async {
    await app.notes.save(d15, 'x');
    await app.notes.save(d15, '  ');
    expect(await app.notes.watchNote(d15).first, isNull);
  });
}
