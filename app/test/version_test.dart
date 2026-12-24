import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/core/app_version.dart';

void main() {
  test('the version the app reports is the one it is built as', () {
    final line = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'));
    expect(line.split(':')[1].trim().split('+').first, appVersion);
  });
}
