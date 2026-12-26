import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/core/format/numbers.dart';
import 'package:vonky_measure/data/drafts.dart';
import 'package:vonky_measure/data/ledger.dart';
import 'package:vonky_measure/data/local_db.dart';
import 'package:vonky_measure/data/models.dart';
import 'package:vonky_measure/data/store.dart';
import 'package:vonky_measure/features/piece/diff.dart';
import 'package:vonky_measure/features/piece/edit_session.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a length is the same length in the other unit', () {
    expect(toUnit(40, 'in', 'cm'), 101.6);
    expect(toUnit(101.6, 'cm', 'in'), 40);
    expect(toUnit(36.5, 'in', 'cm'), 92.71);
    expect(toUnit(92.71, 'cm', 'in'), 36.5);
    expect(toUnit(125, 'cm', 'cm'), 125);
  });

  test('switching the unit converts what is typed, and back again', () {
    final store = Store(Ledger(LocalDb.inMemory()));
    final id = store.addPiece(
      clientName: 'Ada',
      ageGroup: 'adult',
      kind: 'Gown',
      photoId: Ledger.newId(),
    );
    store.addMeasurement(
      garmentId: id,
      sizes: const Sizes('in', {'bust': 40, 'waist': 36.5}),
    );
    final piece = store.pieces().single;
    final edit = EditSession.open(store, Drafts(store), piece);
    addTearDown(edit.dispose);
    edit.boxes['hip']?.dispose();
    edit.addPart('hip');
    edit.boxes['hip']!.text = 'about 40';

    edit.setUnit('cm');
    expect(edit.boxes['bust']!.text, '101.6');
    expect(edit.boxes['waist']!.text, '92.71');
    expect(edit.boxes['hip']!.text, 'about 40', reason: 'not a size: left');
    edit.boxes['hip']!.text = '';

    expect(edit.finish(), isTrue);
    final saved = store.versions(id);
    expect(saved, hasLength(2), reason: 'the inches version is kept');
    expect(saved.first.unit, 'cm');
    expect(saved.first.values, {'bust': 101.6, 'waist': 92.71});
    // Nothing was made bigger or smaller, so that is all the history says.
    expect(whatChanged(saved.first, saved.last), 'now in centimetres');

    final again = EditSession.open(store, Drafts(store), piece);
    addTearDown(again.dispose);
    again
      ..setUnit('in')
      ..setUnit('in');
    expect(again.boxes['bust']!.text, '40');
    expect(again.boxes['waist']!.text, '36.5');
  });
}
