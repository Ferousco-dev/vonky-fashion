import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/data/account.dart';
import 'package:vonky_measure/data/ledger_reset.dart';
import 'package:vonky_measure/data/me.dart';
import 'package:vonky_measure/data/models.dart';
import 'package:vonky_measure/data/op.dart';
import 'package:vonky_measure/data/sync.dart';
import 'package:vonky_measure/features/piece/close_corner.dart';

import 'fake_server.dart';
import 'sync_test.dart' show Device;

void main() {
  permSwitchTests();
  test('details saved by an older app allow everything until refreshed', () {
    final me = Me.fromJson({
      'user': {'name': 'Ada', 'email': 'a@example.test'},
      'shop': {
        'id': 's',
        'name': 'Vonky',
        'code': 'ABCDEFGH',
        'role': 'worker',
      },
    });
    expect(me.can('amounts'), isTrue);
    expect(me.teams, isEmpty);
  });

  test('reading again keeps unsent work and drops the rest', () async {
    final server = FakeServer();
    final phone = Device(server);
    phone.snap('Sent');
    await phone.sync.run();
    final kept = phone.snap('Not sent yet');
    phone.store.ledger.resync();
    expect(phone.store.pieces().map((p) => p.id), [kept]);
    expect(phone.store.ledger.waitingCount, 2);
    await phone.sync.run();
    expect(phone.store.pieces(), hasLength(2), reason: 'read back from server');
  });

  test(
    'a change the server refuses is undone here, the rest is sent',
    () async {
      final server = FakeServer()..refuse.add(Kinds.measurementAdd);
      final phone = Device(server);
      final cloth = phone.snap('Ada');
      phone.store.addMeasurement(
        garmentId: cloth,
        sizes: const Sizes('in', {'bust': 36}),
      );
      expect(phone.store.versions(cloth), hasLength(1));
      expect(await phone.sync.run(), SyncState.idle);
      expect(phone.sync.refused.value, 1);
      expect(phone.store.versions(cloth), isEmpty);
      expect(phone.store.pieces(), hasLength(1));
      expect(phone.store.ledger.waitingCount, 0);
      expect(
        server.ledger.any((op) => op.kind == Kinds.measurementAdd),
        isFalse,
      );
    },
  );

  testWidgets('no receipt button for someone who may not make receipts', (
    tester,
  ) async {
    Future<void> show(VoidCallback? onReceipt) => tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: [
            TopCorners(
              showing: const AlwaysStoppedAnimation(1),
              away: 0,
              onClose: () {},
              onReceipt: onReceipt,
            ),
          ],
        ),
      ),
    );
    await show(() {});
    expect(find.byIcon(CupertinoIcons.doc_text), findsOneWidget);
    await show(null);
    expect(find.byIcon(CupertinoIcons.doc_text), findsNothing);
    expect(find.byIcon(CupertinoIcons.xmark), findsOneWidget);
  });
}

// Kept apart from the tests above: the switches the admin flicks.
void permSwitchTests() {
  test('switching "change" on brings "see", and "see" off takes "change"', () {
    expect(flipPerm({}, 'edit_amounts', true), {'amounts', 'edit_amounts'});
    expect(
      flipPerm({'see_receipts', 'receipts'}, 'see_receipts', false),
      <String>{},
    );
    expect(flipPerm({'see_sizes'}, 'see_phones', true), {
      'see_sizes',
      'see_phones',
    });
    expect(
      permGroups.values.expand((g) => g).toSet(),
      permNames.keys.toSet(),
      reason: 'every switch sits in a group',
    );
  });
}
