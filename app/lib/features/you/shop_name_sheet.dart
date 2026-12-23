import 'package:flutter/widgets.dart';

import '../../app/scope.dart';
import '../../app/tabs.dart';
import '../../core/brand/colors.dart';
import '../../core/layout/sheet.dart';
import '../../core/widgets/field.dart';
import '../../core/widgets/sheet_bar.dart';

/// Opens the sheet where the admin renames the shop.
Future<void> showShopName(BuildContext context, String name) => overTabs(
  () => showSheet<void>(context, snug: true, _ShopNameSheet(name: name)),
);

class _ShopNameSheet extends StatefulWidget {
  const _ShopNameSheet({required this.name});

  final String name;

  @override
  State<_ShopNameSheet> createState() => _ShopNameSheetState();
}

class _ShopNameSheetState extends State<_ShopNameSheet> {
  late final _name = TextEditingController(text: widget.name);
  bool _busy = false;
  String? _problem;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    final problem = await AppScope.of(context).account!.renameShop(_name.text);
    if (!mounted) return;
    if (problem == null) return Navigator.of(context).pop();
    setState(() {
      _busy = false;
      _problem = problem;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ready = _name.text.trim().isNotEmpty && !_busy;
    return ColoredBox(
      color: VonkyColors.group,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetBar(
            title: 'Shop name',
            onClose: () => Navigator.of(context).pop(),
            onDone: ready ? _save : null,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: Field(
              label: 'Name',
              controller: _name,
              autofocus: true,
              limit: 60,
              error: _problem,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => ready ? _save() : null,
            ),
          ),
        ],
      ),
    );
  }
}
