import '../../core/brand/radii.dart';
import 'package:flutter/widgets.dart';

import '../../app/scope.dart';
import '../../core/brand/colors.dart';
import '../../core/widgets/ask.dart';
import '../../core/widgets/info_group.dart';
import '../../core/widgets/toast.dart';
import '../../data/models.dart';
import '../measure/part_row.dart';
import '../measure/parts.dart';
import '../measure/unit_picker.dart';
import 'edit_session.dart';
import 'panel_head.dart';
import 'sizes_list.dart';

/// The sheet under a cloth's photo: its sizes, and a pen to change them.
class SizesPanel extends StatefulWidget {
  const SizesPanel({
    super.key,
    required this.piece,
    required this.scroll,
    required this.sheet,
    required this.startEditing,
  });

  final Piece piece;
  final ScrollController scroll;
  final DraggableScrollableController sheet;
  final bool startEditing;

  @override
  State<SizesPanel> createState() => _SizesPanelState();
}

class _SizesPanelState extends State<SizesPanel> {
  EditSession? _edit;

  @override
  void initState() {
    super.initState();
    if (widget.startEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
    }
  }

  @override
  void dispose() {
    // Leaving the screen saves the same way the tick does.
    _edit
      ?..removeListener(_redraw)
      ..finish()
      ..dispose();
    super.dispose();
  }

  void _redraw() => setState(() {});

  void _start() {
    if (!mounted || _edit != null) return;
    final scope = AppScope.of(context);
    setState(() {
      _edit = EditSession.open(scope.store, scope.drafts, widget.piece)
        ..addListener(_redraw);
    });
    if (widget.sheet.isAttached) {
      widget.sheet.animateTo(
        1,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _finish() {
    final edit = _edit!..removeListener(_redraw);
    final added = edit.finish();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _edit = null);
    edit.dispose();
    if (added) Toast.done(context, 'Saved. Earlier versions are kept.');
  }

  Future<void> _addPart() async {
    final typed = await askText(
      context,
      title: 'Add a part',
      placeholder: 'Cuff',
    );
    final part = partKey(typed ?? '');
    if (part.isNotEmpty && part.length <= 60) _edit?.addPart(part);
  }

  List<Widget> _editing(EditSession edit) => [
    UnitPicker(unit: edit.unit, onChanged: edit.setUnit),
    InfoGroup(
      rows: [
        for (final box in edit.boxes.entries)
          PartRow(
            part: box.key,
            controller: box.value,
            unit: edit.unit,
            wrong: edit.wrong.contains(box.key),
            onChanged: edit.changed,
          ),
        InfoRow(label: 'Add a part', onTap: _addPart),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final edit = _edit;
    final below = MediaQuery.paddingOf(context).bottom;
    // Clipped, not only painted round: a card scrolling up must not poke a
    // square corner out past the panel's round one.
    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
      child: ColoredBox(
        color: VonkyColors.group,
        child: ListView(
          controller: widget.scroll,
          // No bounce: at rest, a pull down moves the whole cloth instead.
          physics: const ClampingScrollPhysics(),
          padding: EdgeInsets.only(bottom: below + 28),
          children: [
            PanelHead(
              piece: widget.piece,
              note: edit == null
                  ? null
                  : (edit.saved ? 'Saved' : 'Saves as you type'),
              editing: edit != null,
              onPen: !AppScope.of(context).can('edit_sizes')
                  ? null
                  : (edit == null ? _start : _finish),
            ),
            if (edit == null)
              SizesList(
                garmentId: widget.piece.id,
                phone: widget.piece.phone,
                amount: widget.piece.amount,
              )
            else
              ..._editing(edit),
          ],
        ),
      ),
    );
  }
}
