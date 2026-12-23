import 'package:flutter/cupertino.dart';

import '../../app/scope.dart';
import '../../app/tabs.dart';
import '../../core/brand/colors.dart';
import '../../core/layout/sheet.dart';
import '../../core/widgets/field.dart';
import '../../core/widgets/info_group.dart';
import '../../core/widgets/row_icon.dart';
import '../../core/widgets/sheet_bar.dart';
import '../../data/ledger.dart';
import '../../data/prefs.dart';
import '../create/pick_photo.dart';
import 'face.dart';

/// Opens the sheet where you change your name and photo.
Future<void> showEditProfile(BuildContext context) =>
    overTabs(() => showSheet<void>(context, const EditProfileSheet()));

/// Name and photo. A picture is kept as soon as it is picked; the
/// name is kept by the tick. Closing the sheet leaves the name as it was.
class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({super.key});

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  TextEditingController? _name;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _name ??= TextEditingController(text: AppScope.of(context).prefs.name);
  }

  @override
  void dispose() {
    _name?.dispose();
    super.dispose();
  }

  void _done() {
    final scope = AppScope.of(context);
    if (scope.prefs.setName(_name!.text)) {
      scope.session?.profile.changed();
      Navigator.of(context).pop();
    }
  }

  /// Picks a picture on a sheet over this one, keeps it on the device and
  /// drops the one it replaced.
  Future<void> _change() async {
    final scope = AppScope.of(context);
    final bytes = await pickPhoto(context);
    if (bytes == null) return;
    final id = Ledger.newId();
    scope.files.save(id, bytes);
    final before = scope.prefs.setPhoto(id);
    if (before != null) scope.files.remove(before);
    scope.session?.profile.changed();
  }

  @override
  Widget build(BuildContext context) {
    final prefs = AppScope.of(context).prefs;
    final ready = _name!.text.trim().isNotEmpty;
    return ColoredBox(
      color: VonkyColors.group,
      child: Column(
        children: [
          SheetBar(
            title: 'Edit profile',
            onClose: () => Navigator.of(context).pop(),
            onDone: ready ? _done : null,
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: prefs.changed,
              builder: (context, _, _) => ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  Center(
                    child: GestureDetector(
                      onTap: () => _change(),
                      child: Face(photoId: prefs.photoId, name: prefs.name),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 22),
                    child: Field(
                      label: 'Name',
                      hint: 'Ada Obi',
                      controller: _name!,
                      limit: Prefs.nameLimit,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => ready ? _done() : null,
                    ),
                  ),
                  InfoGroup(
                    rows: [
                      InfoRow(
                        leading: const RowIcon(CupertinoIcons.person_fill),
                        label: 'Photo',
                        value: prefs.photoId == null ? 'Add' : 'Change',
                        onTap: () => _change(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
