import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../data/db/app_db.dart';
import '../data/backup_service.dart';
import '../data/item_repository.dart';
import '../data/note_repository.dart';
import '../domain/day_clock.dart';
import '../features/home_shell.dart';
import 'actions.dart';
import 'backups.dart';
import 'drafts.dart';
import 'settings.dart';
import 'skin.dart';
import 'today.dart';

class DailyFocusApp extends StatefulWidget {
  const DailyFocusApp({
    required this.db,
    required this.clock,
    required this.settings,
    this.backupFiles = const DeviceBackupFiles(),
    super.key,
  });

  final AppDb db;
  final DayClock clock;
  final Settings settings;
  final BackupFiles backupFiles;

  @override
  State<DailyFocusApp> createState() => _DailyFocusAppState();
}

class _DailyFocusAppState extends State<DailyFocusApp> {
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  late final _items = ItemRepository(widget.db, widget.clock);
  late final _notes = NoteRepository(widget.db, widget.clock);
  late final _today = Today(widget.clock);
  late final _backups = Backups(
    BackupService(widget.db),
    widget.backupFiles,
    widget.settings,
  );
  late final _actions = AppActions(_items, _notes, _today, _messenger);

  @override
  void initState() {
    super.initState();
    // Önceki açılışta "Geri al" süresi dolmadan kapanan silmeler.
    unawaited(_items.finalizeDeletions());
  }

  @override
  void dispose() {
    _today.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider.value(value: _items),
      Provider.value(value: _notes),
      Provider.value(value: _actions),
      Provider.value(value: _backups),
      Provider(create: (_) => Drafts()),
      ChangeNotifierProvider.value(value: _today),
      ChangeNotifierProvider.value(value: widget.settings),
    ],
    child: Consumer<Settings>(
      builder: (context, settings, _) => MaterialApp(
        title: 'DailyFocus',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: _messenger,
        theme: buildTheme(Skin.resolve(settings.style, Brightness.light)),
        darkTheme: buildTheme(Skin.resolve(settings.style, Brightness.dark)),
        themeMode: settings.mode,
        locale: const Locale('tr'),
        supportedLocales: const [Locale('tr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const HomeShell(),
      ),
    ),
  );
}
