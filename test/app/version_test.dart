import 'dart:io';

import 'package:dailyfocus/app/version.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('görünen sürüm pubspec ile aynıdır', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version: ([^+\s]+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    expect(appVersion, version);
  });
}
