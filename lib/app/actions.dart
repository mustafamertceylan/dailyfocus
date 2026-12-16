import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/item_repository.dart';
import '../data/note_repository.dart';
import '../domain/day.dart';
import '../domain/models.dart';
import '../ui/format.dart';
import 'today.dart';

/// Ekranların ortak yazma yolu: işlemi yapar, sonucu bildirir, geri aldırır.
class AppActions {
  AppActions(this.items, this.notes, this._today, this._messenger);

  final ItemRepository items;
  final NoteRepository notes;
  final Today _today;
  final GlobalKey<ScaffoldMessengerState> _messenger;

  DateTime _holdUntil = DateTime.fromMillisecondsSinceEpoch(0);

  /// İşaret çizilirken satırın yerinde kalacağı kalan süre.
  Duration get hold {
    final left = _holdUntil.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  Future<bool> toggle(Item item, Day day, {required bool done}) {
    _holdUntil = DateTime.now().add(const Duration(milliseconds: 420));
    if (done) unawaited(HapticFeedback.lightImpact());
    return run(() async {
      if (!done) {
        await items.uncomplete(item.id, day);
        return;
      }
      final undo = await items.complete(item.id, day);
      if (item.type == ItemType.goal) {
        _announce('Hedefe ulaştın: ${item.title}', undo);
      }
    });
  }

  Future<bool> moveTo(Item item, Day to) => run(() async {
    final undo = await items.move([item.id], to, shownToday: _today.day);
    final where = to == _today.day
        ? 'Bugüne'
        : to == _today.day.next
        ? 'Yarına'
        : '${dayMonth(to, _today.day)} gününe';
    _announce('$where alındı: ${item.title}', undo);
  });

  Future<bool> allToTomorrow(List<Item> list) => run(() async {
    final undo = await items.moveToTomorrow([
      for (final item in list) item.id,
    ], shownToday: _today.day);
    _announce('${list.length} iş yarına alındı', undo);
  });

  Future<bool> delete(Item item) => run(() async {
    final undo = await items.delete(item.id, shownToday: _today.day);
    _announce('Silindi: ${item.title}', undo, deletedIds: [item.id]);
  });

  /// Alışkanlığı bırakır; geçmişi kalır.
  Future<bool> archive(Item habit) => run(() async {
    final undo = await items.archiveHabit(habit.id, shownToday: _today.day);
    _announce('Bırakıldı: ${habit.title}', undo);
  });

  Future<bool> resume(Item habit) => run(() async {
    await items.resumeHabit(habit.id);
    _show('Yeniden listede: ${habit.title}');
  });

  Future<bool> saveNote(Day day, String content) =>
      run(() => notes.save(day, content));

  /// Notu siler; "Geri al" [before] metnini geri getirir.
  Future<bool> clearNote(Day day, {required String before}) => run(() async {
    await notes.save(day, '');
    if (before.trim().isEmpty) return;
    _announce('Not silindi', () => notes.restore(day, before));
  });

  /// Yapılamayan işlemi kullanıcıya söyler; başarılıysa true döner.
  Future<bool> run(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on RuleException catch (error) {
      _fail(violationText(error.violation));
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
      _fail(saveFailedText);
    }
    return false;
  }

  void _fail(String text) {
    _holdUntil = DateTime.fromMillisecondsSinceEpoch(0);
    _show(text);
  }

  /// Ekrandaki "Geri al". Üstüne yenisi gelirse kaybolmaz: silmeler
  /// birleşir, diğerleri yenisi geri alınınca yeniden görünür.
  _Notice? _live;

  void _announce(String text, Undo undo, {List<String> deletedIds = const []}) {
    final live = _live;
    if (live == null || deletedIds.isEmpty || live.deletedIds.isEmpty) {
      return _display(_Notice(text, undo, deletedIds: deletedIds, below: live));
    }
    final ids = [...live.deletedIds, ...deletedIds];
    _display(
      _Notice(
        '${ids.length} kayıt silindi',
        () async {
          final last = await undo();
          return await live.undo() && last;
        },
        deletedIds: ids,
        below: live.below,
      ),
    );
  }

  void _display(_Notice notice) {
    _live = notice;
    final bar = _show(
      notice.text,
      action: SnackBarAction(label: 'Geri al', onPressed: () => _undo(notice)),
    );
    bar?.closed.then((reason) {
      if (identical(_live, notice)) _expire(notice);
    });
  }

  Future<void> _undo(_Notice notice) async {
    if (!identical(_live, notice)) return;
    _live = null;
    var undone = false;
    await run(() async {
      undone = await notice.undo();
      if (!undone) _show('Kayıt değiştiği için geri alınamadı.');
    });
    final below = notice.below;
    if (below == null) return;
    // Bu arada yeni bir bildirim çıktıysa onun üstüne yazılmaz.
    undone && _live == null ? _display(below) : _expire(below);
  }

  /// Süresi dolanların artık geri dönüşü yoktur; silinenler temizlenir.
  void _expire(_Notice notice) {
    if (identical(_live, notice)) _live = null;
    final ids = [
      for (_Notice? n = notice; n != null; n = n.below) ...n.deletedIds,
    ];
    if (ids.isNotEmpty) unawaited(items.finalizeDeletions(ids));
  }

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _show(
    String text, {
    SnackBarAction? action,
  }) {
    final messenger = _messenger.currentState;
    messenger?.hideCurrentSnackBar();
    return messenger?.showSnackBar(
      SnackBar(
        content: Text(text, maxLines: 3, overflow: TextOverflow.ellipsis),
        action: action,
        persist: false,
        duration: Duration(seconds: action == null ? 3 : 6),
      ),
    );
  }
}

class _Notice {
  const _Notice(
    this.text,
    this.undo, {
    required this.deletedIds,
    required this.below,
  });

  final String text;
  final Undo undo;

  /// Süre dolunca kalıcı temizlenecek kayıtlar.
  final List<String> deletedIds;

  /// Bu bildirim geri alınınca yeniden görünecek olan.
  final _Notice? below;
}
