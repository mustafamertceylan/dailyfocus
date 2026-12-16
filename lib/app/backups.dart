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

  /// Son geri yüklemeden önceki kayıtların saklandığı an; yoksa null.
  Future<DateTime?> get previousSavedAt async {
    final file = await _previous;
    return file.existsSync() ? file.lastModifiedSync() : null;
  }

  /// Son geri yüklemeden önceki kayıtlara döner. Şimdikiler onların yerine
  /// saklanır, yani bu da geri alınabilir.
  Future<bool> restorePrevious(
    Future<bool> Function(BackupCandidate backup) confirm,
  ) async {
    final file = await _previous;
    return _restore(BackupCandidate(file, '', _service.inspect(file)), confirm);
  }

  Future<bool> _restore(
    BackupCandidate backup,
    Future<bool> Function(BackupCandidate backup) confirm,
  ) async {
    if (!await confirm(backup)) return false;
    final previous = await _previous;
    // Eski kopya, yenisi ve aktarım tamamlanmadan silinmez.
    final fresh = File('${previous.path}.yeni');
    if (fresh.existsSync()) await fresh.delete();
    try {
      await _service.restore(backup.file, safetyCopy: fresh);
    } catch (_) {
      if (fresh.existsSync()) await fresh.delete();
      rethrow;
    }
    await fresh.rename(previous.path);
    return true;
  }

  Future<File> get _previous async =>
      File(p.join((await _files.private).path, 'onceki-kayitlar.sqlite'));

  Future<T> _withTemp<T>(Future<T> Function(Directory dir) action) async {
    final dir = await Directory.systemTemp.createTemp('dailyfocus_yedek');
    try {
      return await action(dir);
    } finally {
      await dir.delete(recursive: true);
    }
  }
}
