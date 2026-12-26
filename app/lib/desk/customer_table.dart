import 'package:flutter/widgets.dart';

import '../core/brand/colors.dart';
import '../core/format/numbers.dart';
import '../core/format/when.dart';
import '../data/customers.dart';
import '../features/create/choices.dart';
import 'cells.dart';
import 'hover.dart';

/// Every customer, one row each. Click a heading to sort, a row to open
/// that customer. The total is left out for people who may not see prices.
class CustomerTable extends StatelessWidget {
  const CustomerTable({
    super.key,
    required this.rows,
    required this.by,
    required this.up,
    required this.onSort,
    required this.prices,
    required this.onOpen,
  });

  final List<Customer> rows;
  final String by;
  final bool up;
  final ValueChanged<String> onSort;
  final bool prices;
  final ValueChanged<Customer> onOpen;

  static const _phone = 144.0;
  static const _age = 82.0;
  static const _cloths = 66.0;

  Widget _head(String id, String label, {double? width, bool right = false}) =>
      sortHead(
        id,
        label,
        width: width,
        by: by,
        up: up,
        onSort: onSort,
        right: right,
      );

  Widget _row(Customer c, {required bool age}) => Hover(
    onTap: () => onOpen(c),
    radius: 10,
    child: Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: VonkyColors.line, width: 0.5)),
      ),
      child: Row(
        children: [
          initial(c.name),
          const SizedBox(width: 6),
          tableCell(tableText(c.name, strong: true)),
          tableCell(
            tableText(c.phone ?? '\u2013', quiet: c.phone == null),
            width: _phone,
          ),
          if (age)
            tableCell(
              tableText(ageGroups[c.ageGroup] ?? '\u2013', quiet: true),
              width: _age,
            ),
          tableCell(tableText('${c.cloths}'), width: _cloths, right: true),
          if (prices)
            tableCell(
              tableText(c.total == null ? '\u2013' : money(c.total!)),
              width: moneyWidth,
              right: true,
            ),
          tableCell(
            tableText(
              c.lastAt == null
                  ? '\u2013'
                  : when(DateTime.fromMillisecondsSinceEpoch(c.lastAt!)),
              quiet: true,
            ),
            width: dateWidth,
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final others =
          _phone + _age + _cloths + dateWidth + (prices ? moneyWidth : 0);
      // In a small window the age group makes room for the name.
      return _table(age: box.maxWidth - 52 - others >= nameWidth);
    },
  );

  Widget _table({required bool age}) => Column(
    children: [
      Container(
        padding: const EdgeInsets.fromLTRB(44, 0, 8, 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: VonkyColors.line)),
        ),
        child: Row(
          children: [
            _head('name', 'Customer'),
            tableCell(tableText('Phone', quiet: true), width: _phone),
            if (age)
              tableCell(tableText('Age group', quiet: true), width: _age),
            _head('cloths', 'Cloths', width: _cloths, right: true),
            if (prices)
              _head('total', 'Total agreed', width: moneyWidth, right: true),
            _head('last', 'Last cloth', width: dateWidth),
          ],
        ),
      ),
      Expanded(
        child: rows.isEmpty
            ? Center(child: tableText('Nobody here yet.', quiet: true))
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: rows.length,
                itemBuilder: (_, i) => _row(rows[i], age: age),
              ),
      ),
    ],
  );
}
