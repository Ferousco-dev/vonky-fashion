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

  Widget _head(String id, String label, int flex, {bool right = false}) =>
      sortHead(id, label, flex, by: by, up: up, onSort: onSort, right: right);

  Widget _row(Customer c) => Hover(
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
          tableCell(tableText(c.name, strong: true), 5),
          tableCell(tableText(c.phone ?? '\u2013', quiet: c.phone == null), 4),
          tableCell(
            tableText(ageGroups[c.ageGroup] ?? '\u2013', quiet: true),
            2,
          ),
          tableCell(tableText('${c.cloths}'), 2, right: true),
          if (prices)
            tableCell(
              tableText(c.total == null ? '\u2013' : money(c.total!)),
              3,
              right: true,
            ),
          tableCell(
            tableText(
              c.lastAt == null
                  ? '\u2013'
                  : when(DateTime.fromMillisecondsSinceEpoch(c.lastAt!)),
              quiet: true,
            ),
            3,
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        padding: const EdgeInsets.fromLTRB(44, 0, 8, 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: VonkyColors.line)),
        ),
        child: Row(
          children: [
            _head('name', 'Customer', 5),
            tableCell(tableText('Phone', quiet: true), 4),
            tableCell(tableText('Age group', quiet: true), 2),
            _head('cloths', 'Cloths', 2, right: true),
            if (prices) _head('total', 'Total agreed', 3, right: true),
            _head('last', 'Last cloth', 3),
          ],
        ),
      ),
      Expanded(
        child: rows.isEmpty
            ? Center(child: tableText('Nobody here yet.', quiet: true))
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: rows.length,
                itemBuilder: (_, i) => _row(rows[i]),
              ),
      ),
    ],
  );
}
