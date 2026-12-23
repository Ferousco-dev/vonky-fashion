import 'package:flutter/widgets.dart';

import '../../app/scope.dart';
import '../../app/tabs.dart';
import '../../core/brand/colors.dart';
import '../../core/layout/sheet.dart';
import '../../core/widgets/code_boxes.dart';
import '../../core/widgets/field.dart';
import '../../core/widgets/sheet_bar.dart';
import '../../core/widgets/toast.dart';

/// Opens the sheet to join a team with its code, or to start a new one.
Future<void> showTeamSheet(BuildContext context, {required bool join}) =>
    overTabs(
      () => showSheet<void>(context, snug: true, _TeamSheet(join: join)),
    );

class _TeamSheet extends StatefulWidget {
  const _TeamSheet({required this.join});

  final bool join;

  @override
  State<_TeamSheet> createState() => _TeamSheetState();
}

class _TeamSheetState extends State<_TeamSheet> {
  final _text = TextEditingController();
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _ready =>
      !_busy &&
      (widget.join ? _text.text.length == 8 : _text.text.trim().isNotEmpty);

  Future<void> _go() async {
    if (!_ready) return;
    final scope = AppScope.of(context);
    // Entering another team clears this phone, so nothing may be unsent.
    if (scope.store.ledger.waitingCount > 0) {
      return setState(() => _problem = unsent);
    }
    setState(() => _busy = true);
    final account = scope.account!;
    final before = account.me?.shopId;
    final problem = widget.join
        ? await account.joinShop(_text.text)
        : await account.startShop(_text.text);
    if (!mounted) return;
    if (problem != null) {
      return setState(() {
        _busy = false;
        _problem = problem;
      });
    }
    final asked = widget.join && account.me?.shopId == before;
    Navigator.of(context).pop();
    if (asked) {
      Toast.done(context, 'Request sent to the admin.');
    }
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: VonkyColors.group,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetBar(
          title: widget.join ? 'Join a team' : 'Start a team',
          onClose: () => Navigator.of(context).pop(),
          onDone: _ready ? _go : null,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: widget.join
              ? Column(
                  children: [
                    CodeBoxes(
                      controller: _text,
                      length: 8,
                      autofocus: true,
                      label: 'Team code',
                      onChanged: (_) => setState(() => _problem = null),
                    ),
                    if (_problem != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          _problem!,
                          style: TextStyle(color: VonkyColors.danger),
                        ),
                      ),
                  ],
                )
              : Field(
                  label: 'Team name',
                  controller: _text,
                  autofocus: true,
                  limit: 60,
                  error: _problem,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _go(),
                ),
        ),
      ],
    ),
  );
}

const unsent = 'Still sending your work. Try again soon.';
