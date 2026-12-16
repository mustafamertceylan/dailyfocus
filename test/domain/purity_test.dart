import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Katman sınırları: domain saf Dart, data arayüzden habersiz.
void main() {
  Iterable<String> importsOf(String dir) => Directory(dir)
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))
      .expand((f) => f.readAsLinesSync())
      .where((line) => line.startsWith('import '));

  test('domain yalnız clock ve kendi dosyalarını kullanır', () {
    final allowed = RegExp(
      r"^import '(dart:async|package:clock/clock\.dart|[a-z_]+\.dart)'",
    );
    final foreign = importsOf('lib/domain').where((l) => !allowed.hasMatch(l));
    expect(foreign, isEmpty);
  });

  test('data Flutter arayüzüne ve ekranlara bağlı değildir', () {
    final forbidden = RegExp(
      'package:(flutter|provider)/|screens/|widgets/|providers/',
    );
    expect(importsOf('lib/data').where(forbidden.hasMatch), isEmpty);
  });
}
