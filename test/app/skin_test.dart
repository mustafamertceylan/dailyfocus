import 'dart:math';

import 'package:dailyfocus/app/skin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (max(x, y) + .05) / (min(x, y) + .05);
}

void main() {
  // Flutter'ın kontrast denetimi fosforlu çizgi gibi çift zeminli metinde
  // yanılıyor; bu yüzden kullanılan renk çiftleri doğrudan ölçülür.
  for (final style in AppStyle.values) {
    for (final brightness in Brightness.values) {
      final s = Skin.resolve(style, brightness);
      final text = {
        'metin / kâğıt': (s.print, s.paper),
        'ikincil metin / kâğıt': (s.printSoft, s.paper),
        'metin / seçili zemin': (s.print, s.paperSoft),
        'yazılan / kâğıt': (s.ink, s.paper),
        'seçili düğme': (s.onInk, s.ink),
        'metin / vurgu': (s.print, s.mark),
        'vurgu metni': (s.onMark, s.mark),
        'bugün işareti': (s.onSpark, s.spark),
        'geciken / kâğıt': (s.late, s.paper),
        'sil yazısı': (s.paper, s.late),
        'kapak metni': (s.onCover, s.cover),
        'kapak ikincil': (s.onCoverSoft, s.cover),
        'kapak koyu': (s.onCoverSoft, s.coverDeep),
        'bildirim': (s.paper, s.print),
        'başlık / kâğıt': (s.title, s.paper),
        'başlık / pano': (s.title, s.paperSoft),
        'ikincil / pano': (s.printSoft, s.paperSoft),
        'bugün / pano': (s.ink, s.paperSoft),
        'üst alan': (s.onPlate, s.plate),
        'ana düğme': (s.onGo, s.go),
        'kaydırma yazısı': (
          brightness == Brightness.dark ? s.print : s.ink,
          s.inkSoft,
        ),
      };
      final shapes = {'kutu kenarı': (s.edge, s.paper)};
      test('${style.name} ${brightness.name}: renkler okunur', () {
        for (final MapEntry(:key, value: (a, b)) in text.entries) {
          expect(contrast(a, b), greaterThanOrEqualTo(4.5), reason: key);
        }
        for (final MapEntry(:key, value: (a, b)) in shapes.entries) {
          expect(contrast(a, b), greaterThanOrEqualTo(3), reason: key);
        }
      });
    }
  }
}
