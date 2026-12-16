import 'dart:io';

import 'package:dailyfocus/app/app.dart';
import 'package:dailyfocus/app/backups.dart';
import 'package:dailyfocus/app/settings.dart';
import 'package:dailyfocus/app/skin.dart';
import 'package:dailyfocus/data/backup_service.dart';
import 'package:dailyfocus/domain/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/support.dart';

/// Dosya seçicinin yerine geçer.
class _FakeFiles implements BackupFiles {
  _FakeFiles(this.dir);

  final Directory dir;

  /// Kullanıcının seçeceği dosya; null ise vazgeçer.
  File? choice;
  bool cancelSave = false;
  bool failSave = false;
  String? savedName;

  File get saved => File(p.join(dir.path, 'kaydedilen.sqlite'));

  @override
  Future<String?> save(File source, String name) async {
    if (failSave) throw PlatformException(code: 'io');
    if (cancelSave) return null;
    await source.copy(saved.path);
    return savedName = name;
  }

  @override
  Future<String?> pick(File target) async {
    if (choice == null) return null;
    await choice!.copy(target.path);
    return 'yedek.sqlite';
  }

  @override
  Future<Directory> get private async => dir;
}

void main() {
  late TestApp app;
  late Settings settings;
  late _FakeFiles files;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = Settings(await SharedPreferences.getInstance());
    app = TestApp();
    final dir = Directory.systemTemp.createTempSync('dailyfocus_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    files = _FakeFiles(dir);
  });

  /// Gerçek dosya işlemleri bitene kadar bekler.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      DailyFocusApp(
        db: app.db,
        clock: app.clock,
        settings: settings,
        backupFiles: files,
      ),
    );
    await settle(tester);
    await tester.tap(find.byTooltip('Menü'));
    await settle(tester);
    await tester.tap(find.text('Ayarlar'));
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Yedekleme'), 100);
    await tester.ensureVisible(find.text('Yedekleme'));
    await settle(tester);
    await tester.tap(find.text('Yedekleme'));
    await settle(tester);
  }

  Future<void> stop(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  }

  Future<List<String>> tasks(WidgetTester tester) async =>
      titles((await tester.runAsync(() => app.view(d15)))!.tasks);

  testWidgets('yedek alınır, sonra geri yüklenir ve geri alınır', (
    tester,
  ) async {
    await tester.runAsync(() => app.task('Eski'));
    await tester.runAsync(() => app.notes.save(d15, 'Not'));
    await open(tester);
    expect(find.text('Henüz yedek alınmadı'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Yedek al'));
    await settle(tester);
    expect(files.savedName, 'DailyFocus-yedek-2026-12-15.sqlite');
    expect(find.text('Yedek kaydedildi'), findsOneWidget);
    expect(find.text('Son yedek: Bugün'), findsOneWidget);
    expect(find.text('Bu kayıtlara dön'), findsNothing);
    final reopened = Settings(await SharedPreferences.getInstance());
    expect(reopened.lastBackup, app.now);

    await tester.runAsync(() => app.task('Yeni'));
    files.choice = files.saved;
    // Bildirim düğmenin üstünden kalksın.
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    await tester.ensureVisible(find.text('Yedek dosyası seç'));
    await settle(tester);
    await tester.tap(find.text('Yedek dosyası seç'));
    await settle(tester);
    expect(find.textContaining('Yedekte 1 görev, 1 not var'), findsOneWidget);
    await tester.tap(find.text('Vazgeç'));
    await settle(tester);
    expect(await tasks(tester), unorderedEquals(['Eski', 'Yeni']));

    await tester.tap(find.text('Yedek dosyası seç'));
    await settle(tester);
    await tester.tap(find.text('Geri yükle').last);
    await settle(tester);
    expect(find.text('Kayıtlar geri yüklendi'), findsOneWidget);
    expect(await tasks(tester), ['Eski']);

    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Bu kayıtlara dön'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await settle(tester);
    await tester.tap(find.text('Bu kayıtlara dön'));
    await settle(tester);
    await tester.tap(find.text('Geri yükle').last);
    await settle(tester);
    expect(await tasks(tester), unorderedEquals(['Eski', 'Yeni']));
    expect(files.dir.listSync().length, 2, reason: 'artık dosya kalmaz');
    await stop(tester);
  });

  test('art arda geri yüklemeler ilk kayıtları ezmez', () async {
    final backups = Backups(BackupService(app.db), files, settings);
    Future<bool> yes(BackupCandidate _) async => true;
    Future<List<String>> now() async => titles((await app.view(d15)).tasks);
    final service = BackupService(app.db);
    final empty = File(p.join(files.dir.path, 'bos.db'));
    await service.export(empty);
    await app.task('Gerçek');
    files.choice = empty;
    for (var i = 0; i < 3; i++) {
      await backups.pickAndRestore(yes);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(await now(), isEmpty);
    final kept = await backups.previous;
    expect(kept.map((r) => r.backup.content.tasks), [0, 0, 1]);

    await backups.restorePrevious(kept.last, yes);
    expect(await now(), ['Gerçek']);
    expect(await backups.previous, hasLength(3));

    await backups.pickAndRestore(yes);
    expect(await backups.previous, hasLength(3), reason: 'en eskisi silinir');
  });

  testWidgets('yanlış dosya reddedilir, kayıtlar durur', (tester) async {
    await tester.runAsync(() => app.task('Korunan'));
    files.choice = File(p.join(files.dir.path, 'foto.jpg'))
      ..writeAsStringSync('yedek değil ' * 99);
    await open(tester);
    await tester.tap(find.text('Yedek dosyası seç'));
    await settle(tester);
    expect(
      find.text('Bu dosya yedek değil ya da bozuk. Kayıtların değişmedi.'),
      findsOneWidget,
    );
    expect(await tasks(tester), ['Korunan']);
    await stop(tester);
  });

  testWidgets('vazgeçilen ya da yazılamayan yedek alınmış sayılmaz', (
    tester,
  ) async {
    await open(tester);
    files.cancelSave = true;
    await tester.tap(find.widgetWithText(FilledButton, 'Yedek al'));
    await settle(tester);
    expect(settings.lastBackup, isNull);
    expect(find.byType(SnackBar), findsNothing);

    files.failSave = true;
    await tester.tap(find.widgetWithText(FilledButton, 'Yedek al'));
    await settle(tester);
    expect(tester.takeException(), isA<PlatformException>());
    expect(find.textContaining('Yedek kaydedilemedi'), findsOneWidget);
    expect(settings.lastBackup, isNull);
    await stop(tester);
  });

  test('inspect silinenleri saymaz', () async {
    final id = await app.task('Silinen');
    await app.items.delete(id);
    await app.items.create(
      const ItemDraft(title: 'Su', type: ItemType.habit, weeklyTarget: 7),
    );
    final service = BackupService(app.db);
    await service.export(files.saved);
    final content = service.inspect(files.saved);
    expect(content.tasks, 0);
    expect(content.habits, 1);
    expect(content.notes, 0);
  });

  for (final style in AppStyle.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('taşma ve erişilebilirlik: ${style.name}, yazı $scale', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(360, 720);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final handle = tester.ensureSemantics();
        settings.style = style;
        await tester.runAsync(() => BackupService(app.db).export(files.saved));
        files.choice = files.saved;
        await open(tester);
        Future<void> check() async {
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        }

        await check();
        await tester.scrollUntilVisible(
          find.text('Yedek dosyası seç'),
          100,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(find.text('Yedek dosyası seç'));
        await settle(tester);
        await tester.tap(find.text('Yedek dosyası seç'));
        await settle(tester);
        expect(find.textContaining('hiç kayıt yok'), findsOneWidget);
        await check();
        handle.dispose();
        await stop(tester);
      });
    }
  }
}
