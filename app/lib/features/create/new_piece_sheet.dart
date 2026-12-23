import '../../core/layout/sheet.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../app/scope.dart';
import '../../app/tabs.dart';
import '../../core/brand/colors.dart';
import '../../core/format/numbers.dart';
import '../../core/widgets/field.dart';
import '../../core/widgets/sheet_bar.dart';
import '../../data/customers.dart';
import '../../data/ledger.dart';
import 'choices.dart';
import 'name_suggest.dart';
import 'photo_pick.dart';

/// Opens the sheet for a new cloth. Gives the new cloth's id, or null
/// when the sheet was closed or dragged away.
Future<String?> showNewPiece(BuildContext context) =>
    overTabs(() => showSheet<String>(context, const NewPieceSheet()));

/// Photo, who it is for, their phone number, age group and kind of cloth. The tick
/// stays off until all of them are there.
class NewPieceSheet extends StatefulWidget {
  const NewPieceSheet({super.key});

  @override
  State<NewPieceSheet> createState() => _NewPieceSheetState();
}

class _NewPieceSheetState extends State<NewPieceSheet> {
  final _name = TextEditingController();
  final _kind = TextEditingController();
  final _phone = TextEditingController();
  final _amount = TextEditingController();
  String _age = 'adult';
  Uint8List? _photo;

  /// The customer picked from the suggestions. Typing again clears it.
  String? _client;

  bool get _ready =>
      _photo != null &&
      _name.text.trim().isNotEmpty &&
      _kind.text.trim().isNotEmpty;

  @override
  void dispose() {
    _name.dispose();
    _kind.dispose();
    _phone.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _pick(Customer c) => setState(() {
    _client = c.id;
    _name.value = TextEditingValue(
      text: c.name,
      selection: TextSelection.collapsed(offset: c.name.length),
    );
    _phone.text = c.phone ?? '';
    _age = c.ageGroup ?? _age;
  });

  void _done() {
    final scope = AppScope.of(context);
    // The photo is on the device before the cloth exists, so the cloth is
    // never shown without it.
    final photoId = Ledger.newId();
    scope.files.save(photoId, _photo!);
    final id = scope.store.addPiece(
      clientName: _name.text,
      knownId: _client,
      phone: _phone.text,
      mayEdit: scope.can('edit_customers'),
      ageGroup: _age,
      kind: _kind.text,
      photoId: photoId,
      amount: readMoney(_amount.text),
    );
    Navigator.of(context).pop(id);
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: VonkyColors.group,
      child: Column(
        children: [
          SheetBar(
            title: 'New cloth',
            onClose: () => Navigator.of(context).pop(),
            onDone: _ready ? _done : null,
          ),
          Expanded(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                PhotoPick(
                  photo: _photo,
                  onPicked: (bytes) => setState(() => _photo = bytes),
                ),
                const SizedBox(height: 20),
                Field(
                  label: 'Name',
                  hint: 'Ada Obi',
                  controller: _name,
                  limit: 120,
                  onChanged: (_) => setState(() => _client = null),
                ),
                if (_client == null)
                  NameSuggest(typed: _name.text, onPick: _pick),
                const SizedBox(height: 18),
                phoneField(_phone),
                const SizedBox(height: 18),
                AgePicker(
                  age: _age,
                  onChanged: (age) => setState(() => _age = age),
                ),
                const SizedBox(height: 18),
                Field(
                  label: 'Kind of cloth',
                  hint: 'Cap',
                  controller: _kind,
                  limit: 60,
                  onChanged: (_) => setState(() {}),
                ),
                if (AppScope.of(context).can('edit_amounts')) ...[
                  const SizedBox(height: 18),
                  amountField(_amount),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
