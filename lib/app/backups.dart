import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/backup_service.dart';
import 'settings.dart';

/// Kullanıcının dosya seçtiği yer. Vazgeçilirse null döner, dosyanın adı
/// bilinmiyorsa boş olabilir.
abstract interface class BackupFiles {
  Future<String?> save(File source, String name);
  Future<String?> pick(File target);

  /// Uygulamanın kendi kalıcı klasörü.
  Future<Directory> get private;
}

class DeviceBackupFiles implements BackupFiles {
  const DeviceBackupFiles();

  static const _channel = MethodChannel('dailyfocus/backup_files');

  @override
  Future<String?> save(File source, String name) =>
      _channel.invokeMethod('save', {'path': source.path, 'name': name});

  @override
  Future<String?> pick(File target) =>
      _channel.invokeMethod('pick', {'path': target.path});

  @override
  Future<Directory> get private => getApplicationSupportDirectory();
}

/// Geri yüklemeye hazır, denetlenmiş dosya.
class BackupCandidate {
  const BackupCandidate(this.file, this.name, this.content);

  final File file;
  final String name;
  final BackupContent content;
}

/// Bir geri yüklemeden önce telefonda duran kayıtlar.
class PreviousRecords {
  const PreviousRecords(this.backup, this.savedAt);

  final BackupCandidate backup;
  final DateTime savedAt;
}

/// Yedekleme ekranının işlemleri (D25).
class Backups {
  Backups(this._service, this._files, this._settings);

  final BackupService _service;
  final BackupFiles _files;
  final Settings _settings;

  /// Kullanıcı vazgeçerse false döner.
  Future<bool> create(DateTime now) => _withTemp((dir) async {
    final file = File(p.join(dir.path, 'yedek.sqlite'));
    await _service.export(file);
    final date = now.toIso8601String().substring(0, 10);
    final saved = await _files.save(file, 'DailyFocus-yedek-$date.sqlite');
    if (saved == null) return false;
    _settings.lastBackup = now;
    return true;
  });

  /// Dosya seçtirir, [confirm] onay verirse geri yükler. Yapılmadıysa false.
  Future<bool> pickAndRestore(
    Future<bool> Function(BackupCandidate backup) confirm,
  ) => _withTemp((dir) async {
    final file = File(p.join(dir.path, 'secilen.sqlite'));
    final name = await _files.pick(file);
    if (name == null) return false;
    return _restore(
      BackupCandidate(file, name, _service.inspect(file)),
      confirm,
    );
  });

  /// Geri yüklemelerden önce saklanan kayıtlar, en yenisi başta.
  Future<List<PreviousRecords>> get previous async {
    final result = <PreviousRecords>[];
    for (final file in await _previousFiles) {
      try {
        result.add(
          PreviousRecords(
            BackupCandidate(file, '', _service.inspect(file)),
            file.lastModifiedSync(),
          ),
        );
      } on BackupException {
        continue;
      }
    }
    return result;
  }

  /// Saklanan kayıtlara döner. Şimdikiler onların yerine saklanır, yani bu da
  /// geri alınabilir.
  Future<bool> restorePrevious(
    PreviousRecords records,
    Future<bool> Function(BackupCandidate backup) confirm,
  ) async {
    if (!await _restore(records.backup, confirm)) return false;
    await records.backup.file.delete();
    return true;
  }

  Future<bool> _restore(
    BackupCandidate backup,
    Future<bool> Function(BackupCandidate backup) confirm,
  ) async {
    if (!await confirm(backup)) return false;
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final kept = File(
      p.join((await _files.private).path, '$_previousName-$stamp.sqlite'),
    );
    // Aktarım bitmeden listeye girmez.
    final fresh = File('${kept.path}.yeni');
    try {
      await _service.restore(backup.file, safetyCopy: fresh);
    } catch (_) {
      if (fresh.existsSync()) await fresh.delete();
      rethrow;
    }
    await fresh.rename(kept.path);
    // Az önce geri yüklenen kopyayı çağıran siler; sayıya girmez.
    final others = (await _previousFiles).where(
      (file) => file.path != backup.file.path,
    );
    for (final old in others.skip(_previousLimit)) {
      await old.delete();
    }
    return true;
  }

  static const _previousName = 'onceki-kayitlar';
  static const _previousLimit = 3;

  Future<List<File>> get _previousFiles async {
    final files = [
      for (final entry in (await _files.private).listSync())
        if (entry is File &&
            p.basename(entry.path).startsWith(_previousName) &&
            entry.path.endsWith('.sqlite'))
          entry,
    ];
    final times = {for (final f in files) f.path: f.lastModifiedSync()};
    return files..sort((a, b) {
      // Dosya zamanı saniyeliktir; eşitse adındaki damga belirler.
      final byTime = times[b.path]!.compareTo(times[a.path]!);
      return byTime != 0 ? byTime : b.path.compareTo(a.path);
    });
  }

  Future<T> _withTemp<T>(Future<T> Function(Directory dir) action) async {
    final dir = await Directory.systemTemp.createTemp('dailyfocus_yedek');
    try {
      return await action(dir);
    } finally {
      await dir.delete(recursive: true);
    }
  }
}
