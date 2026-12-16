import 'dart:async';

import 'package:flutter/material.dart';

import '../data/item_repository.dart';
import '../domain/day.dart';
import '../domain/models.dart';
import '../ui/format.dart';
import 'today.dart';

/// Ekranların ortak yazma yolu: işlemi yapar, sonucu bildirir, geri aldırır.
class AppActions {
  AppActions(this.items, this._today, this._messenger);

  final ItemRepository items;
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
    _announce(
      'Silindi: ${item.title}',
      undo,
      onExpired: () => unawaited(items.finalizeDeletions([item.id])),
    );
  });

  /// Kural dışı işlemi kullanıcıya söyler; başarılıysa true döner.
  Future<bool> run(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on RuleException catch (error) {
      _holdUntil = DateTime.fromMillisecondsSinceEpoch(0);
      _show(violationText(error.violation));
      return false;
    }
  }

  void _announce(String text, Undo undo, {VoidCallback? onExpired}) {
    final bar = _show(
      text,
      action: SnackBarAction(
        label: 'Geri al',
        onPressed: () => run(() async {
          if (!await undo()) _show('Kayıt değiştiği için geri alınamadı.');
        }),
      ),
    );
    if (onExpired == null) return;
    bar?.closed.then((reason) {
      if (reason != SnackBarClosedReason.action) onExpired();
    });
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
