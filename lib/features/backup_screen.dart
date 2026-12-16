import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/backups.dart';
import '../app/settings.dart';
import '../app/skin.dart';
import '../app/today.dart';
import '../data/backup_service.dart';
import '../domain/day.dart';
import '../ui/chrome.dart';
import '../ui/controls.dart';
import '../ui/format.dart';
import '../ui/paper.dart';

/// "Son yedek: Dün" ya da "Henüz yedek alınmadı".
String lastBackupText(DateTime? at, Day today) => at == null
    ? 'Henüz yedek alınmadı'
    : 'Son yedek: ${relativeDay(Day.of(at), today)}';

String _contentText(BackupContent content) {
  final parts = [
    if (content.tasks > 0) '${content.tasks} görev',
    if (content.habits > 0) '${content.habits} alışkanlık',
    if (content.goals > 0) '${content.goals} hedef',
    if (content.notes > 0) '${content.notes} not',
  ];
  return parts.isEmpty ? 'hiç kayıt yok' : '${parts.join(', ')} var';
}

String _errorText(BackupError error) => switch (error) {
  BackupError.unreadable => 'Bu dosya yedek değil ya da bozuk.',
  BackupError.notDailyFocus => 'Bu dosya DailyFocus yedeği değil.',
  BackupError.newerVersion =>
    'Bu yedek uygulamanın daha yeni bir sürümünden. Önce uygulamayı güncelle.',
};

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  late final _backups = context.read<Backups>();
  bool _busy = false;
  List<PreviousRecords> _previous = const [];

  @override
  void initState() {
    super.initState();
    _loadPrevious();
  }

  Future<void> _loadPrevious() async {
    final previous = await _backups.previous;
    if (mounted) setState(() => _previous = previous);
  }

  Future<void> _run(
    Future<bool> Function() action, {
    required String done,
    required String failed,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    // Eski bir "Geri al", değişen kayıtlara dokunmasın.
    messenger.clearSnackBars();
    setState(() => _busy = true);
    String? message;
    try {
      if (await action()) message = done;
    } on BackupException catch (error) {
      message = '${_errorText(error.error)} Kayıtların değişmedi.';
    } on Exception catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
      message = failed;
    }
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
    if (!mounted) return;
    setState(() => _busy = false);
    await _loadPrevious();
  }

  Future<void> _create() => _run(
    () => _backups.create(context.read<Today>().now),
    done: 'Yedek kaydedildi',
    failed: 'Yedek kaydedilemedi. Başka bir yer seçip yeniden dene.',
  );

  Future<void> _restore(
    Future<bool> Function(Future<bool> Function(BackupCandidate)) action,
  ) => _run(
    () => action(_confirm),
    done: 'Kayıtlar geri yüklendi',
    failed: 'Geri yüklenemedi. Kayıtların değişmedi.',
  );

  Future<bool> _confirm(BackupCandidate backup) async {
    if (!mounted) return false;
    final skin = Skin.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: skin.paper,
        surfaceTintColor: Colors.transparent,
        scrollable: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(skin.corner),
        ),
        title: Text('Kayıtlar değişsin mi?', style: skin.heading(22)),
        content: Text(
          '${backup.name.isEmpty ? '' : '${backup.name}\n\n'}'
          '${backup.name.isEmpty ? 'Önceki kayıtlarda' : 'Yedekte'} '
          '${_contentText(backup.content)}. Telefondaki bütün '
          'kayıtların yerine bunlar gelir.\n\n'
          'Şimdiki kayıtların bir kopyası saklanır, bu ekrandan geri '
          'dönebilirsin.',
          style: skin.text(16),
        ),
        actions: [
          TextAction(
            'Vazgeç',
            onPressed: () => Navigator.of(context).pop(false),
          ),
          TextAction(
            'Geri yükle',
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final today = context.watch<Today>().day;
    final last = context.watch<Settings>().lastBackup;
    final soft = skin.text(14, color: skin.printSoft);

    Widget section(List<Widget> children) => Container(
      padding: const EdgeInsets.all(16),
      decoration: bottomRule(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    return OverPage(
      title: 'Yedekleme',
      child: ListView(
        children: [
          const SectionTitle('Yedek al', indent: 16),
          section([
            Text(
              lastBackupText(last, today),
              style: skin.text(17, weight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Text(
              'Bütün kayıtların ve notların tek dosyaya yazılır. Telefon '
              'bozulursa kaybolmaması için dosyayı Drive gibi telefon dışında '
              'bir yere kaydet.',
              style: soft,
            ),
            const SizedBox(height: 14),
            InkAction('Yedek al', onPressed: _busy ? null : _create),
            const SizedBox(height: 10),
            Text(
              'Dosya şifreli değildir. Dosyaya ulaşan herkes içini okuyabilir.',
              style: soft,
            ),
          ]),
          const SectionTitle('Geri yükle', indent: 16),
          section([
            Text(
              'Yedekteki kayıtlar telefondakilerin yerine geçer. Dosyayı '
              'seçince içinde ne olduğunu gösterip sana sorar.',
              style: soft,
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: _busy ? null : () => _restore(_backups.pickAndRestore),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                foregroundColor: skin.ink,
                side: BorderSide(color: skin.edge, width: 1.5),
                textStyle: skin.text(16, weight: FontWeight.w600),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(skin.corner),
                ),
              ),
              child: const Text('Yedek dosyası seç'),
            ),
          ]),
          if (_previous.isNotEmpty) ...[
            const SectionTitle('Önceki kayıtlar', indent: 16),
            section([
              Text(
                'Son üç geri yüklemeden önceki kayıtların burada saklanır.',
                style: soft,
              ),
            ]),
            for (final records in _previous)
              section([
                Text(
                  '${relativeDay(Day.of(records.savedAt), today)}, '
                  '${TimeOfDay.fromDateTime(records.savedAt).format(context)}',
                  style: skin.text(16, weight: FontWeight.w500),
                ),
                Text(_contentText(records.backup.content), style: soft),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Transform.translate(
                    offset: const Offset(-12, 0),
                    child: TextAction(
                      'Bu kayıtlara dön',
                      onPressed: _busy
                          ? null
                          : () => _restore(
                              (confirm) =>
                                  _backups.restorePrevious(records, confirm),
                            ),
                    ),
                  ),
                ),
              ]),
          ],
        ],
      ),
    );
  }
}
