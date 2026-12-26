import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/format/numbers.dart';
import '../../data/drafts.dart';
import '../../data/models.dart';
import '../../data/store.dart';
import '../measure/parts.dart';

/// One visit to the editor. What is typed saves by itself a moment later.
/// Leaving turns it all into one new version; earlier versions stay.
class EditSession extends ChangeNotifier {
  EditSession._(
    this._drafts,
    this.garmentId,
    this.parentId,
    this.unit,
    this.boxes,
  );

  /// Starts from the latest version. A cloth with no sizes yet opens with
  /// the parts used the last time this kind was made, or else the usual
  /// parts for that kind.
  factory EditSession.open(Store store, Drafts drafts, Piece piece) {
    final last = store.versions(piece.id).firstOrNull;
    final before = store.partsFor(piece.kind);
    final parts =
        last?.values.keys ??
        (before.isNotEmpty ? before : startingParts(piece.kind));
    return EditSession._(drafts, piece.id, last?.id, last?.unit ?? 'in', {
      for (final part in parts)
        part: TextEditingController(
          text: last == null ? '' : size(last.values[part]!),
        ),
    });
  }

  final Drafts _drafts;
  final String garmentId;
  final String? parentId;
  final Map<String, TextEditingController> boxes;
  String unit;

  /// Parts whose typed size could not be read.
  final wrong = <String>{};

  /// True once what is on screen has been saved.
  bool saved = false;
  Timer? _wait;

  void changed() {
    saved = false;
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 400), _save);
    notifyListeners();
  }

  /// Switches between inches and centimetres. The sizes already typed are
  /// the same lengths afterwards: 40 in becomes 101.6 cm.
  void setUnit(String picked) {
    if (picked == unit) return;
    for (final box in boxes.values) {
      final value = readSize(box.text);
      if (value != null) box.text = size(toUnit(value, unit, picked));
    }
    unit = picked;
    changed();
  }

  void addPart(String part) {
    boxes[part] ??= TextEditingController();
    notifyListeners();
  }

  void _save() {
    final values = <String, double>{};
    wrong.clear();
    boxes.forEach((part, box) {
      if (box.text.trim().isEmpty) return;
      final value = readSize(box.text);
      value == null ? wrong.add(part) : values[part] = value;
    });
    _drafts.save(garmentId, parentId, Sizes(unit, values));
    saved = true;
    notifyListeners();
  }

  /// Leaves the editor. True when a new version was added.
  bool finish() {
    if (_wait?.isActive ?? false) {
      _wait!.cancel();
      _save();
    }
    return _drafts.commit(garmentId);
  }

  @override
  void dispose() {
    _wait?.cancel();
    for (final box in boxes.values) {
      box.dispose();
    }
    super.dispose();
  }
}
