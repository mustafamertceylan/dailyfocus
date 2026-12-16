import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/settings.dart';
import 'data/db/app_db.dart';
import 'domain/day_clock.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  LicenseRegistry.addLicense(() async* {
    for (final (name, file) in [
      ('IBM Plex', 'OFL'),
      ('Barlow', 'OFL-Barlow'),
      ('Gabarito', 'OFL-Gabarito'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString('assets/fonts/$file.txt'));
    }
  });
  runApp(
    DailyFocusApp(
      db: AppDb.open(),
      clock: DayClock(),
      settings: Settings(await SharedPreferences.getInstance()),
    ),
  );
}
