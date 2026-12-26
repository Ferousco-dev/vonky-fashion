import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/data/ledger.dart';
import 'package:vonky_measure/data/ledger_reset.dart';
import 'package:vonky_measure/data/local_db.dart';
import 'package:vonky_measure/data/models.dart';
import 'package:vonky_measure/data/photo_disk.dart';
import 'package:vonky_measure/data/photo_sync.dart';
import 'package:vonky_measure/data/store.dart';
import 'package:vonky_measure/data/sync.dart';

import 'fake_server.dart';

class Device {
  Device(FakeServer server) {
    sync = Sync(
      store.ledger,
      server,
      photos: PhotoSync(store.ledger, files, server),
    );
  }
  final store = Store(Ledger(LocalDb.inMemory()));
  final files = DiskPhotos(Directory.systemTemp.createTempSync('vonky-test'));
  late final Sync sync;

  /// Snaps a cloth: the photo is kept on the device, then the cloth is added.
  String snap(String who, {String kind = 'Gown', int size = 4}) {
    final photo = Ledger.newId();
    files.save(photo, Uint8List.fromList(List.filled(size, 7)));
    return store.addPiece(
      clientName: who,
      ageGroup: 'adult',
      kind: kind,
      photoId: photo,
    );
  }
}

Sizes bust(double value) => Sizes('in', {'bust': value});

void main() {
  test('work done offline reaches the server when it comes back', () async {
    final server = FakeServer()..offline = true;
    final phone = Device(server);
    phone.snap('Ada');

    expect(await phone.sync.run(), SyncState.offline);
    expect(server.ledger, isEmpty);
    expect(phone.store.ledger.waitingCount, 2);

    server.offline = false;
    expect(await phone.sync.run(), SyncState.idle);
    expect(server.ledger, hasLength(2));
    expect(server.photos, hasLength(1));
    expect(phone.store.ledger.waitingCount, 0);
  });

  test('a lost reply and a retry do not store anything twice', () async {
    final server = FakeServer();
    final phone = Device(server);
    phone.snap('Ada');

    server.loseNextReply = true;
    expect(await phone.sync.run(), SyncState.offline);
    expect(server.ledger, hasLength(2));
    expect(phone.store.ledger.waitingCount, 2);

    expect(await phone.sync.run(), SyncState.idle);
    expect(await phone.sync.run(), SyncState.idle);
    expect(server.ledger, hasLength(2));
    expect(server.photoPuts, 1, reason: 'the photo is sent once');
    expect(phone.store.pieces(), hasLength(1));
    expect(phone.store.ledger.waitingCount, 0);
  });

  test('a cloth and its photo show up on another device', () async {
    final server = FakeServer();
    final phone = Device(server);
    final laptop = Device(server);
    final id = phone.snap('Ada', kind: 'Cap');
    await phone.sync.run();
    await laptop.sync.run();

    final piece = laptop.store.piece(id)!;
    expect((piece.clientName, piece.kind), ('Ada', 'Cap'));
    expect(laptop.files.of(piece.photoId!).readAsBytesSync(), [7, 7, 7, 7]);
    await laptop.sync.run();
    expect(server.photoPuts, 1, reason: 'a fetched photo is not sent back');
  });

  test(
    'a photo that is not on the server yet does not stop the sync',
    () async {
      final server = FakeServer();
      final phone = Device(server);
      final laptop = Device(server);
      final id = phone.snap('Ada');
      await phone.sync.run();
      final kept = Map.of(server.photos);
      server.photos.clear();

      expect(await laptop.sync.run(), SyncState.idle);
      final photo = laptop.store.piece(id)!.photoId!;
      expect(laptop.files.has(photo), isFalse);

      server.photos.addAll(kept);
      await laptop.sync.run();
      expect(laptop.files.has(photo), isTrue);
    },
  );

  test('a photo this phone took comes back after logging out and in', () async {
    final server = FakeServer();
    final phone = Device(server);
    final id = phone.snap('Ada');
    await phone.sync.run();
    // Logging out removes the file; logging in reads the cloth again and
    // sees it as this phone's own, still to send.
    final photo = phone.store.piece(id)!.photoId!;
    phone.files.of(photo).deleteSync();
    phone.store.ledger.db.execute('UPDATE photos SET uploaded = 0');
    await phone.sync.run();
    expect(phone.files.has(photo), isTrue);
    expect(server.photoPuts, 1, reason: 'it is not sent a second time');
  });

  test('a photo the server refuses does not hold up the rest', () async {
    final server = FakeServer();
    final phone = Device(server);
    phone.snap('Ada', size: 500);
    phone.snap('Bola');
    expect(await phone.sync.run(), SyncState.idle);
    expect(await phone.sync.run(), SyncState.idle);
    expect(server.photos, hasLength(1));
    expect(server.ledger, hasLength(4));
  });

  test(
    'two devices measuring the same cloth offline both keep their work',
    () async {
      final server = FakeServer();
      final phone = Device(server);
      final laptop = Device(server);
      final garment = phone.snap('Ada');
      final base = phone.store.addMeasurement(
        garmentId: garment,
        sizes: bust(36),
      );
      await phone.sync.run();
      await laptop.sync.run();
      expect(laptop.store.versions(garment).single.id, base);

      // Both go offline and save a different set from the same starting point.
      phone.store.addMeasurement(
        garmentId: garment,
        parentId: base,
        sizes: bust(37),
      );
      laptop.store.addMeasurement(
        garmentId: garment,
        parentId: base,
        sizes: bust(35.5),
      );
      await phone.sync.run();
      await laptop.sync.run();
      await phone.sync.run();

      for (final device in [phone, laptop]) {
        final versions = device.store.versions(garment);
        expect(versions.map((v) => v.values['bust']).toSet(), {
          36.0,
          37.0,
          35.5,
        });
        expect(versions.where((v) => v.parentId == base), hasLength(2));
      }
      expect(server.ledger, hasLength(5));
    },
  );

  test('many changes go up in batches and come down in pages', () async {
    final server = FakeServer()..pageSize = 40;
    final phone = Device(server);
    final laptop = Device(server);
    for (var i = 0; i < 130; i++) {
      phone.store.addMeasurement(garmentId: Ledger.newId(), sizes: bust(30));
    }
    server.dropNextPush = true;
    expect(await phone.sync.run(), SyncState.offline);
    expect(await phone.sync.run(), SyncState.idle);
    expect(await laptop.sync.run(), SyncState.idle);
    expect(server.ledger, hasLength(130));
    expect(laptop.store.ledger.cursor, 130);
  });

  test('two sync runs at once share one run', () async {
    final server = FakeServer();
    final phone = Device(server);
    phone.snap('Ada');
    await Future.wait([phone.sync.run(), phone.sync.run(), phone.sync.run()]);
    expect(server.ledger, hasLength(2));
    expect((server.pushes, server.photoPuts), (1, 1));
  });

  test('a copy thrown away while a read is on its way is read again', () async {
    final server = FakeServer();
    final admin = Device(server);
    final worker = Device(server);
    admin.snap('Ada');
    await admin.sync.run();
    await worker.sync.run();
    expect(worker.store.pieces(), hasLength(1));

    // The admin changes what the worker may see. The worker's phone hears
    // of it in the middle of a sync, and starts its copy again.
    server.duringPull = worker.store.ledger.resync;
    expect(await worker.sync.run(), SyncState.idle);
    expect(worker.store.pieces(), hasLength(1), reason: 'not left empty');
    expect(worker.store.ledger.cursor, server.ledger.length);
  });
}
