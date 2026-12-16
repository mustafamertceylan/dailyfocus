import 'package:dailyfocus/app/app.dart';
import 'package:dailyfocus/app/settings.dart';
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
      ('PlexSans', ['Sans-Regular', 'Sans-Medium', 'Sans-SemiBold']),
      ('PlexCondensed', ['SansCondensed-SemiBold']),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        loader.addFont(rootBundle.load('assets/fonts/IBMPlex$file.ttf'));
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
    expect(find.textContaining('3 iş karar bekliyor'), findsOneWidget);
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
    await tester.tap(find.text('Bitti'));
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

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('erişilebilirlik ve taşma: ${mode.name}, yazı $scale', (
        tester,
      ) async {
        await tester.runAsync(seed);
        settings.mode = mode;
        final handle = tester.ensureSemantics();
        await start(tester, width: 360, height: 720, scale: scale);

        Future<void> check() async {
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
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
      });
    }
  }
}
