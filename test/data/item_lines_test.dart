import 'package:dailyfocus/domain/models.dart';
import 'package:dailyfocus/domain/plan.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  late TestApp app;
  setUp(() => app = TestApp());

  Future<String> at(int line, String title) =>
      app.items.create(ItemDraft(title: title, line: line));

  Future<Map<int, String>> page() async => {
    for (final MapEntry(:key, :value) in placeOnLines(
      (await app.view(app.today)).tasks,
      app.today,
    ).entries)
      key: value.item.title,
  };

  test('iş yazıldığı satırda kalır, satırsızlar boşlara yerleşir', () async {
    await at(2, 'Üçüncü');
    await at(6, 'Yedinci');
    await app.task('Normal');
    await app.items.create(
      const ItemDraft(title: 'Önemli', priority: Priority.high),
    );
    app.now = app.now.add(const Duration(minutes: 1));
    await app.task('Son');
    expect(await page(), {
      0: 'Önemli',
      1: 'Normal',
      2: 'Üçüncü',
      3: 'Son',
      6: 'Yedinci',
    });
  });

  test('bitmek satırı değiştirmez', () async {
    await app.task('A');
    final id = await at(4, 'B');
    final before = await page();
    await app.items.complete(id, d15);
    expect(await page(), before);
  });

  test('aynı satırdaki ikinci iş kaybolmaz', () async {
    await at(0, 'Bir');
    await at(0, 'İki');
    final lines = await page();
    expect(lines.keys, unorderedEquals([0, 1]));
    expect(lines.values, unorderedEquals(['Bir', 'İki']));
  });

  test('başka güne geçen iş satırını bırakır, geri alınca döner', () async {
    final id = await at(5, 'Dişçi');
    final undo = await app.items.moveToTomorrow([id]);
    expect((await app.items.find(id))!.line, isNull);
    expect(await undo(), isTrue);
    expect(await page(), {5: 'Dişçi'});
  });

  test('silinen iş geri alınınca satırına döner', () async {
    final id = await at(5, 'Dişçi');
    final undo = await app.items.delete(id);
    expect(await page(), isEmpty);
    expect(await undo(), isTrue);
    expect(await page(), {5: 'Dişçi'});
  });

  test('alışkanlığın satırı olmaz', () async {
    final id = await at(3, 'Koşu');
    await app.items.changeType(id, ItemType.habit);
    expect((await app.items.find(id))!.line, isNull);
  });
}
