import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/core/layout/wide.dart';

void main() {
  test('phones and tablets never get the desktop screens', () {
    for (final phone in [TargetPlatform.iOS, TargetPlatform.android]) {
      debugDefaultTargetPlatformOverride = phone;
      expect(desktop, isFalse, reason: '$phone');
    }
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    expect(desktop, isTrue);
    debugDefaultTargetPlatformOverride = null;
  });
}
