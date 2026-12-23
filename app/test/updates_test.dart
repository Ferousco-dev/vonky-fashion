import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/core/app_version.dart';
import 'package:vonky_measure/data/updates.dart';

void main() {
  test('the app knows the version pubspec.yaml gives it', () {
    final line = File(
      'pubspec.yaml',
    ).readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    expect(line.split(':').last.trim().split('+').first, appVersion);
  });

  test('only a later version counts as an update', () {
    expect(newer('1.10.0', '1.9.3'), isTrue);
    expect(newer('0.2', '0.1.9'), isTrue);
    expect(newer('1.0.0', '1.0.0'), isFalse);
    expect(newer('1.0', '1.0.0'), isFalse);
    expect(newer('0.9.9', '1.0.0'), isFalse);
    expect(newer('1.0.0+7', '1.0.0+2'), isFalse, reason: 'same version');
  });

  test('a reply is an update only when newer, with a web link', () {
    Release? read(Object? reply) => Updates.read(reply, mine: '1.0.0');
    final ok = read({'version': '1.1.0', 'url': 'https://x.test/a'});
    expect(ok?.version, '1.1.0');
    expect(ok?.url.host, 'x.test');
    expect(read({'version': null}), isNull);
    expect(read({'version': '1.0.0', 'url': 'https://x.test/a'}), isNull);
    expect(read({'version': '2.0.0', 'url': 'file:///etc/passwd'}), isNull);
    expect(read({'version': '2.0.0', 'url': 'vonky://run'}), isNull);
    expect(read({'version': '2.0.0'}), isNull);
    expect(read('nonsense'), isNull);
    final ours = Updates.read(
      {'version': '2.0.0', 'url': '/releases/file/a.zip'},
      mine: '1.0.0',
      base: Uri.parse('https://vonky.test'),
    );
    expect(ours?.url.toString(), 'https://vonky.test/releases/file/a.zip');
    expect(read({'version': '2.0.0', 'url': '/releases/file/a.zip'}), isNull);
  });
}
