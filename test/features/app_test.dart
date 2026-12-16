import 'package:dailyfocus/app/app.dart';
import 'package:dailyfocus/app/settings.dart';
import 'package:dailyfocus/app/skin.dart';
import 'package:dailyfocus/domain/models.dart';
import 'package:dailyfocus/features/edit_screen.dart';
import 'package:dailyfocus/ui/controls.dart';
import 'package:dailyfocus/ui/paper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/support.dart';

void main() {
  late TestApp app;
  late Settings settings;

  setUpAll(() async {
    for (final (family, files) in [
      (
        'PlexSans',
        ['IBMPlexSans-Regular', 'IBMPlexSans-Medium', 'IBMPlexSans-SemiBold'],
      ),
      ('PlexCondensed', ['IBMPlexSansCondensed-SemiBold']),
      ('Barlow', ['Barlow-Regular', 'Barlow-Medium', 'Barlow-SemiBold']),
      ('BarlowCondensed', ['BarlowCondensed-SemiBold']),
      (
        'Gabarito',
        [
          'Gabarito-Regular',
          'Gabarito-Medium',
          'Gabarito-SemiBold',
          'Gabarito-ExtraBold',
        ],
      ),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
      }
      await loader.load();
    }
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = Settings(await SharedPreferences.getInstance());
    app = TestApp();
  });

  /// Taslaktaki örnek gün.
  Future<void> seed() async {
    await app.addOn(
      d14,
      const ItemDraft(
        title: 'Elektrik faturasını öde',
        priority: Priority.high,
      ),
    );
    await app.items.create(
      const ItemDraft(
        title: 'Sunumun son hâlini gönder',
        priority: Priority.high,
        isMandatory: true,
      ),
    );
    await app.task('Dişçiden randevu al');
    await app.items.complete(await app.task('Kargoyu teslim et'), d15);
    final walk = await app.addOn(
      d15.plus(-30),
      const ItemDraft(title: 'Yürüyüş', type: ItemType.habit, weeklyTarget: 3),
    );
    for (final back in [0, 1, 7, 8, 11, 14, 18, 20]) {
      await app.items.complete(walk, d15.plus(-back));
    }
    await app.items.create(
      const ItemDraft(title: 'Su iç', type: ItemType.habit, weeklyTarget: 7),
    );
    await app.goal('Bitirme raporunu tamamla', d15.plus(7));
    await app.goal('İngilizce B2 sınavını geç', d15.plus(36));
    await app.notes.save(d14, 'Sunum provası iyi geçti.');
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> start(
    WidgetTester tester, {
    double width = 393,
    double height = 873,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      DailyFocusApp(db: app.db, clock: app.clock, settings: settings),
    );
    await settle(tester);
  }

  /// Açık akış ve zamanlayıcıları kapatır; her testin son satırı.
  Future<void> stop(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }

  Finder boxOf(String title) => find.descendant(
    of: find.ancestor(of: find.text(title), matching: find.byType(Row)).first,
    matching: find.byType(CheckMark),
  );

  Future<void> tab(WidgetTester tester, String name) async {
    await tester.tap(find.text(name).last);
    await settle(tester);
  }

  Future<void> menu(WidgetTester tester, String entry) async {
    await tester.tap(find.byTooltip('Menü'));
    await settle(tester);
    await tester.tap(find.text(entry).last);
    await settle(tester);
  }

  testWidgets('boş uygulama Ajanda ile açılır', (tester) async {
    await start(tester);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('Salı'), findsOneWidget);
    expect(find.text('Plan yok'), findsOneWidget);
    expect(find.text('Aralık 2026 · 51. hafta'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('satıra yazılan iş eklenir, işaretlenince sayı artar', (
    tester,
  ) async {
    await start(tester);
    await tester.enterText(find.byType(TextField), 'Ekmek al');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(find.text('0/1 bitti'), findsOneWidget);

    await tester.tap(boxOf('Ekmek al'));
    await settle(tester);
    expect(find.text('1/1 bitti'), findsOneWidget);
    expect(tester.widget<PageCorner>(find.byType(PageCorner)).torn, isTrue);

    await tester.tap(boxOf('Ekmek al'));
    await settle(tester);
    expect(find.text('0/1 bitti'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('sağa kaydırınca yarına geçer, geri alınır', (tester) async {
    await tester.runAsync(() => app.task('Dişçi'));
    await tester.runAsync(() => app.task('Market'));
    await start(tester);
    await tester.drag(find.text('Dişçi'), const Offset(300, 0));
    await settle(tester);
    expect(find.text('Dişçi'), findsNothing);
    expect(find.text('0/1 bitti · 1 taşındı'), findsOneWidget);

    await tester.tap(find.text('Geri al'));
    await settle(tester);
    expect(find.text('Dişçi'), findsOneWidget);
    expect(find.text('0/2 bitti'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('sola kaydırınca silinir, geri alınır', (tester) async {
    await tester.runAsync(() => app.task('Dişçi'));
    await start(tester);
    await tester.drag(find.text('Dişçi'), const Offset(-300, 0));
    await settle(tester);
    expect(find.text('Dişçi'), findsNothing);
    await tester.tap(find.text('Geri al'));
    await settle(tester);
    expect(find.text('Dişçi'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('silme bildirimi kapanınca kayıt kalıcı silinir', (tester) async {
    final id = await tester.runAsync(() => app.task('Dişçi'));
    await start(tester);
    await tester.drag(find.text('Dişçi'), const Offset(-300, 0));
    await settle(tester);
    await tester.pump(const Duration(seconds: 8));
    await settle(tester);
    expect(find.text('Geri al'), findsNothing);
    final rows = await tester.runAsync(app.db.select(app.db.items).get);
    expect(rows!.where((row) => row.id == id), isEmpty);
    await stop(tester);
  });

  testWidgets('gün özeti: hepsi yarına alınır, sayı bildirimle aynıdır', (
    tester,
  ) async {
    await tester.runAsync(seed);
    await start(tester);
    expect(find.text('1/3 bitti'), findsOneWidget);
    await menu(tester, 'Gün özeti');
    expect(
      find.textContaining('Bugünden 2, geçmişten 1 iş karar bekliyor.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Hepsini yarına al'));
    await tester.tap(find.text('Hepsini yarına al'));
    await settle(tester);
    expect(find.text('3 iş yarına alındı'), findsOneWidget);
    expect(find.text('15 Aralık tamam.'), findsOneWidget);
    expect(find.text('1/1 bitti · 3 iş yarına taşındı'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('ayrıntıda başlık ve öncelik kaydedilir', (tester) async {
    final id = await tester.runAsync(() => app.task('Dişçi'));
    await start(tester);
    await tester.tap(find.text('Dişçi'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Dişçiyi ara');
    await tester.tap(find.text('Yüksek'));
    await settle(tester);
    await tester.tap(find.text('Tamam'));
    await settle(tester);
    expect(find.byType(EditScreen), findsNothing);
    expect(find.text('Dişçiyi ara'), findsOneWidget);
    final item = await tester.runAsync(() => app.items.find(id!));
    expect(item!.title, 'Dişçiyi ara');
    expect(item.priority, Priority.high);
    await stop(tester);
  });

  testWidgets('hızlı ekleme: alışkanlık eklenir, tarihsiz hedef uyarır', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.byTooltip('Yeni kayıt ekle'));
    await settle(tester);
    final sheet = find.byType(BottomSheet);
    final field = find.descendant(of: sheet, matching: find.byType(TextField));
    await tester.tap(find.text('Alışkanlık'));
    await tester.enterText(field, 'Kitap oku');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(find.text('Eklendi: Kitap oku · Haftada 5'), findsOneWidget);

    await tester.tap(find.text('Hedef'));
    await tester.enterText(field, 'Maraton');
    await tester.tap(find.text('Ekle'));
    await settle(tester);
    expect(find.text('Hedef için son günü seç.'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('hafta: geçmiş gün düzeltilir, boş güne yazılır', (tester) async {
    await tester.runAsync(
      () => app.addOn(d14, const ItemDraft(title: 'Fatura')),
    );
    await start(tester);
    await tab(tester, 'Hafta');
    await tester.tap(find.text('14'));
    await settle(tester);
    expect(find.text('0/1 bitti'), findsOneWidget);
    await tester.tap(boxOf('Fatura'));
    await settle(tester);
    expect(find.text('1/1 bitti'), findsOneWidget);

    await tester.tap(find.text('18'));
    await settle(tester);
    await tester.tap(find.text('Cuma gününe yaz'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Sinema');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);
    expect(
      (await tester.runAsync(
        () => app.view(d15.plus(3)),
      ))!.tasks.single.item.title,
      'Sinema',
    );
    await stop(tester);
  });

  testWidgets('not yazılınca kaydedilir, boşaltılınca silinir', (tester) async {
    await start(tester);
    await tab(tester, 'Notlar');
    await tester.enterText(find.byType(TextField), 'İyi bir gün');
    await settle(tester);
    expect(find.text('Kaydedildi'), findsOneWidget);
    expect(
      (await tester.runAsync(() => app.notes.watchNote(d15).first))!.content,
      'İyi bir gün',
    );
    await tester.enterText(find.byType(TextField), '');
    await tab(tester, 'Bugün');
    expect(await tester.runAsync(() => app.notes.watchNote(d15).first), isNull);
    await stop(tester);
  });

  Finder lineButton(int line) => find.bySemanticsLabel('$line. satıra yaz');

  testWidgets('Ajanda: istenen satıra yazılır, iş orada kalır', (tester) async {
    await start(tester);
    final top = tester.getTopLeft(find.byType(TextField)).dy;
    await tester.tap(lineButton(3));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Üçüncü');
    // Enter'a basmadan başka satıra geçilir; yazılan yerinde kalır.
    await tester.tap(lineButton(7));
    await settle(tester);
    expect(find.text('0/1 bitti'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Yedinci');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await settle(tester);

    double line(Finder finder) => (tester.getCenter(finder).dy - top) / 50;
    expect(line(find.text('Üçüncü')), inInclusiveRange(2, 3.3));
    expect(line(find.text('Yedinci')), inInclusiveRange(6, 7.5));
    expect(lineButton(1), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(TextField)).dy,
      greaterThan(tester.getTopLeft(find.text('Yedinci')).dy),
    );
    final y = tester.getCenter(find.text('Üçüncü')).dy;
    await tester.tap(boxOf('Üçüncü'));
    await settle(tester);
    expect(tester.getCenter(find.text('Üçüncü')).dy, closeTo(y, 8));
    await stop(tester);
  });

  testWidgets('Ajanda: yarım satır sekme değişince kendi yerinde durur', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(lineButton(5));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Yarım');
    final y = tester.getCenter(find.text('Yarım')).dy;
    await tab(tester, 'Hafta');
    await tab(tester, 'Bugün');
    expect(tester.getCenter(find.text('Yarım')).dy, y);
    await stop(tester);
  });

  testWidgets('Ajanda: notta dokunulan satıra yazılır', (tester) async {
    await start(tester);
    await tab(tester, 'Notlar');
    final field = find.byType(TextField);
    final top = tester.getTopLeft(field);
    Offset lineAt(int line) => top + Offset(60, 10 + 34 * (line - .5));
    Future<void> writeAt(int line, String text) async {
      await tester.tapAt(lineAt(line));
      await settle(tester);
      final before = tester.widget<TextField>(field).controller!.text;
      await tester.enterText(field, '$before$text');
      await settle(tester);
    }

    await writeAt(3, 'üç');
    await writeAt(7, 'yedi');
    final saved = await tester.runAsync(() => app.notes.watchNote(d15).first);
    expect(saved!.content, '\n\nüç\n\n\n\nyedi');
    expect(tester.takeException(), isNull);

    // Dokunup yazmadan çıkmak notu değiştirmez.
    await tester.tapAt(lineAt(12));
    await settle(tester);
    await tab(tester, 'Bugün');
    await tab(tester, 'Notlar');
    expect(
      tester.widget<TextField>(field).controller!.text,
      '\n\nüç\n\n\n\nyedi',
    );
    await stop(tester);
  });

  testWidgets('hafta: günler yana kayar, sekmeye dönünce bu hafta gelir', (
    tester,
  ) async {
    await tester.runAsync(
      () => app.items.create(ItemDraft(title: 'Sinema', dueDay: d15.plus(8))),
    );
    await start(tester, width: 392);
    await tab(tester, 'Hafta');
    expect(find.text('14–20 Aralık'), findsOneWidget);

    // Üç gün kadar, tam hizalamadan bırakılır.
    await tester.timedDrag(
      find.text('18'),
      const Offset(-185, 0),
      const Duration(seconds: 1),
    );
    await settle(tester);
    expect(find.text('17–23 Aralık'), findsOneWidget);
    expect(tester.getCenter(find.text('17')).dx, closeTo(28, 1));
    expect(find.text('Bugün, Salı'), findsOneWidget, reason: 'seçim durur');

    await tester.tap(find.text('23'));
    await settle(tester);
    expect(find.text('Sinema'), findsOneWidget);
    expect(find.text('17–23 Aralık'), findsOneWidget, reason: 'şerit durur');

    await tester.tap(find.byTooltip('Sonraki hafta'));
    await settle(tester);
    expect(find.text('21–27 Aralık'), findsOneWidget);
    await tester.tap(find.byTooltip('Önceki hafta'));
    await settle(tester);
    expect(find.text('14–20 Aralık'), findsOneWidget);
    expect(find.text('Bugün, Salı'), findsOneWidget);

    await tester.fling(find.text('18'), const Offset(-150, 0), 1500);
    await settle(tester);
    expect(find.text('14–20 Aralık'), findsNothing);
    await tab(tester, 'Bugün');
    await tab(tester, 'Hafta');
    expect(find.text('14–20 Aralık'), findsOneWidget);
    await tester.drag(find.text('18'), const Offset(-200, 0));
    await settle(tester);
    expect(find.text('14–20 Aralık'), findsNothing);
    await tab(tester, 'Hafta');
    expect(find.text('14–20 Aralık'), findsOneWidget, reason: 'aynı sekme');
    await stop(tester);
  });

  testWidgets('koyu seçimi kalıcıdır', (tester) async {
    await start(tester);
    await menu(tester, 'Ayarlar');
    await tester.tap(find.text('Koyu'));
    await settle(tester);
    expect(settings.mode, ThemeMode.dark);
    final reopened = Settings(await SharedPreferences.getInstance());
    expect(reopened.mode, ThemeMode.dark);
    await stop(tester);
  });

  testWidgets('tema Ayarlar\'dan seçilir ve kalıcıdır', (tester) async {
    expect(settings.style, AppStyle.ajanda);
    await start(tester);
    await menu(tester, 'Ayarlar');
    await tester.tap(find.text('Odak'));
    await settle(tester);
    final reopened = Settings(await SharedPreferences.getInstance());
    expect(reopened.style, AppStyle.odak);
    await tester.tap(find.text('Tamam'));
    await settle(tester);
    expect(find.text('Bugün boş.'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('Odak: bitince sıradaki gelir, sonunda gün kapanır', (
    tester,
  ) async {
    settings.style = AppStyle.odak;
    await tester.runAsync(
      () => app.items.create(
        const ItemDraft(title: 'Sunum', priority: Priority.high),
      ),
    );
    await tester.runAsync(() => app.task('Dişçi'));
    await start(tester);
    // Sıradaki iş yalnız üstte durur.
    expect(find.text('Sunum'), findsOneWidget);
    expect(find.text('Sırada · Yüksek öncelik'), findsOneWidget);

    // Çift dokunuş yalnız bir işi bitirir.
    await tester.tap(find.text('Bitti'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.text('Bitti'));
    await settle(tester);
    expect(find.text('1/2 bitti'), findsOneWidget);
    expect(find.text('Sırada'), findsOneWidget);

    await tester.tap(find.text('Yarına al'));
    await settle(tester);
    expect(find.text('Bugün tamam.'), findsOneWidget);
    await tester.tap(find.text('Geri al'));
    await settle(tester);
    expect(find.text('Sırada'), findsOneWidget);
    expect(find.text('Dişçi'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('Ritim: panodan bugün ve geçmiş gün işaretlenir', (tester) async {
    settings.style = AppStyle.ritim;
    final id = await tester.runAsync(
      () => app.addOn(
        d15.plus(-7),
        const ItemDraft(
          title: 'Yürüyüş',
          type: ItemType.habit,
          weeklyTarget: 3,
        ),
      ),
    );
    await start(tester);
    await tester.tap(find.bySemanticsLabel('Yürüyüş, Salı'));
    await settle(tester);
    await tester.tap(find.bySemanticsLabel('Yürüyüş, Pazartesi'));
    await settle(tester);
    expect(find.textContaining('2/3'), findsOneWidget);
    // Gelecek gün işaretlenmez.
    await tester.tap(
      find.bySemanticsLabel('Yürüyüş, Çarşamba'),
      warnIfMissed: false,
    );
    await settle(tester);
    final view = await tester.runAsync(() => app.view(d15));
    final habit = view!.habits.singleWhere((h) => h.item.id == id);
    expect(habit.doneDays, {d14, d15});
    await stop(tester);
  });

  testWidgets(
    'yarım yazılan satır sekme değişince ve liste yenilenince durur',
    (tester) async {
      await tester.runAsync(() => app.task('Çöp'));
      await start(tester);
      await tester.enterText(find.byType(TextField), 'Yarım kalan');
      await tester.tap(boxOf('Çöp'));
      await settle(tester);
      expect(find.text('Yarım kalan'), findsOneWidget);
      await tab(tester, 'Hafta');
      await tab(tester, 'Bugün');
      expect(find.text('Yarım kalan'), findsOneWidget);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.showKeyboard(find.byType(TextField));
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle(tester);
      expect(find.text('0/1 bitti'), findsNothing);
      expect(find.text('1/2 bitti'), findsOneWidget);
      await tab(tester, 'Hafta');
      await tab(tester, 'Bugün');
      expect(find.text('Yarım kalan'), findsOneWidget, reason: 'yalnız satır');
      await stop(tester);
    },
  );

  testWidgets('ekleme sayfası kapanınca yazılan durur', (tester) async {
    await start(tester);
    await tester.tap(find.byTooltip('Yeni kayıt ekle'));
    await settle(tester);
    final field = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, 'Yarım');
    await tester.tap(find.byTooltip('Kapat'));
    await settle(tester);
    await tester.tap(find.byTooltip('Yeni kayıt ekle'));
    await settle(tester);
    expect(find.text('Yarım'), findsOneWidget);
    await tester.tap(find.text('Ekle'));
    await settle(tester);
    await tester.tap(find.byTooltip('Kapat'));
    await settle(tester);
    expect(find.text('Yarım'), findsOneWidget, reason: 'yalnız listedeki');
    await stop(tester);
  });

  Future<void> swipeAway(WidgetTester tester, String title) async {
    await tester.drag(find.text(title), const Offset(-380, 0));
    await settle(tester);
  }

  testWidgets('art arda silmeler birlikte geri alınır', (tester) async {
    await tester.runAsync(() => app.task('Bir'));
    await tester.runAsync(() => app.task('İki'));
    await start(tester);
    await swipeAway(tester, 'Bir');
    await swipeAway(tester, 'İki');
    expect(find.text('2 kayıt silindi'), findsOneWidget);
    await tester.tap(find.text('Geri al'));
    await settle(tester);
    expect(find.text('Bir'), findsOneWidget);
    expect(find.text('İki'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('araya başka işlem girse de silme geri alınabilir', (
    tester,
  ) async {
    final id = await tester.runAsync(() => app.task('Silinen'));
    await tester.runAsync(() => app.task('Ertelenen'));
    await start(tester);
    await swipeAway(tester, 'Silinen');
    await tester.drag(find.text('Ertelenen'), const Offset(380, 0));
    await settle(tester);
    expect(find.text('Yarına alındı: Ertelenen'), findsOneWidget);
    await tester.tap(find.text('Geri al'));
    await settle(tester);
    expect(find.text('Silindi: Silinen'), findsOneWidget);
    await tester.tap(find.text('Geri al'));
    await settle(tester);
    expect(find.text('Silinen'), findsOneWidget);
    expect(
      (await tester.runAsync(() => app.items.find(id!)))!.deletedDay,
      null,
    );
    await stop(tester);
  });

  testWidgets('süresi dolan silmeler kalıcı temizlenir', (tester) async {
    final ids = [
      for (final title in ['Bir', 'İki'])
        (await tester.runAsync(() => app.task(title)))!,
    ];
    await start(tester);
    await swipeAway(tester, 'Bir');
    await swipeAway(tester, 'İki');
    await tester.pump(const Duration(seconds: 7));
    await settle(tester);
    expect(find.byType(SnackBar), findsNothing);
    for (final id in ids) {
      expect(await tester.runAsync(() => app.items.find(id)), isNull);
    }
    await stop(tester);
  });

  testWidgets('alışkanlık bırakılır, geçmişi kalır, sürdürülür', (
    tester,
  ) async {
    final id = await tester.runAsync(
      () => app.addOn(
        d14,
        const ItemDraft(title: 'Koşu', type: ItemType.habit, weeklyTarget: 3),
      ),
    );
    await tester.runAsync(() => app.items.complete(id!, d14));
    await start(tester);
    await tester.tap(find.text('Koşu'));
    await settle(tester);
    await tester.tap(find.text('Sil'));
    await settle(tester);
    await tester.tap(find.text('Bırak'));
    await settle(tester);
    expect(find.text('Bırakıldı: Koşu'), findsOneWidget);
    expect(find.text('Koşu'), findsNothing);

    await tab(tester, 'Hafta');
    await tester.ensureVisible(find.text('Koşu'));
    await tester.tap(find.text('Koşu'));
    await settle(tester);
    await tester.tap(find.text('Sürdür'));
    await settle(tester);
    expect(find.text('Sürdür'), findsNothing);
    final view = await tester.runAsync(() => app.view(d15));
    expect(view!.habits.single.doneDays, {d14});
    await stop(tester);
  });

  testWidgets('boşaltılan not geri alınır', (tester) async {
    await tester.runAsync(() => app.notes.save(d14, 'Eski not'));
    await start(tester);
    await tab(tester, 'Notlar');
    await tester.enterText(find.byType(TextField).last, '');
    FocusManager.instance.primaryFocus!.unfocus();
    await settle(tester);
    expect(find.text('Not silindi'), findsOneWidget);
    await tester.tap(find.text('Geri al'));
    await settle(tester);
    expect(find.text('Eski not'), findsOneWidget);
    await stop(tester);
  });

  testWidgets('yazılamayan işlem söylenir, işaret geri döner', (tester) async {
    await tester.runAsync(() => app.task('Ekmek'));
    await start(tester);
    await tester.runAsync(
      () => app.db.customStatement(
        'CREATE TRIGGER dolu BEFORE INSERT ON completions '
        "BEGIN SELECT RAISE(ABORT, 'disk dolu'); END",
      ),
    );
    await tester.tap(boxOf('Ekmek'));
    await settle(tester);
    expect(tester.takeException(), isNotNull);
    expect(find.textContaining('Kaydedilemedi'), findsOneWidget);
    expect(tester.widget<CheckMark>(boxOf('Ekmek')).done, isFalse);
    await stop(tester);
  });

  testWidgets('görev işareti çizilerek belirir', (tester) async {
    await tester.runAsync(() => app.task('Ekmek'));
    await start(tester);
    final before = tester.element(boxOf('Ekmek'));
    await tester.tap(boxOf('Ekmek'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.element(boxOf('Ekmek')), same(before));
    await stop(tester);
  });

  for (final style in AppStyle.values) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets(
          'erişilebilirlik ve taşma: ${style.name} ${mode.name}, yazı $scale',
          (tester) async {
            await tester.runAsync(seed);
            settings
              ..mode = mode
              ..style = style;
            final handle = tester.ensureSemantics();
            await start(tester, width: 360, height: 720, scale: scale);

            Future<void> check() async {
              expect(tester.takeException(), isNull);
              await expectLater(
                tester,
                meetsGuideline(androidTapTargetGuideline),
              );
              await expectLater(
                tester,
                meetsGuideline(labeledTapTargetGuideline),
              );
            }

            Future<void> back() async {
              await tester.binding.handlePopRoute();
              await settle(tester);
            }

            await check();
            await tester.tap(find.byTooltip('Yeni kayıt ekle'));
            await settle(tester);
            await check();
            await back();
            for (final page in ['Gün özeti', 'Ayarlar']) {
              await menu(tester, page);
              await check();
              await back();
            }
            for (final title in ['Elektrik faturasını öde', 'Yürüyüş']) {
              await tester.ensureVisible(find.text(title));
              await settle(tester);
              await tester.tap(find.text(title));
              await settle(tester);
              await check();
              await back();
            }
            await tab(tester, 'Hafta');
            await check();
            await tab(tester, 'Notlar');
            await check();
            handle.dispose();
            await stop(tester);
          },
        );
      }
    }
  }
}
