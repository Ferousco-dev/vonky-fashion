import 'package:flutter/cupertino.dart';

import '../app/scope.dart';
import '../core/brand/colors.dart';
import '../data/customers.dart';
import '../features/home/home_keys.dart';
import '../features/piece/piece_route.dart';
import 'customer_page.dart';
import 'customer_table.dart';
import 'sort.dart';

/// Every customer in one table, like a spreadsheet: click a heading to
/// sort by it, click a row to open that customer's own page.
class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  String _by = 'name';
  bool _up = true;

  /// The customer whose page is open, if any.
  String? _open;

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _sort(String column) => setState(() {
    _up = _by == column ? !_up : true;
    _by = column;
  });

  @override
  Widget build(BuildContext context) {
    final open = _open;
    if (open != null) {
      return CustomerPage(id: open, onBack: () => setState(() => _open = null));
    }
    return Live(
      builder: (context, store) {
        final scope = AppScope.of(context);
        final rows = sortedCustomers(
          store.customers(search: _search.text),
          _by,
          up: _up,
        );
        return Padding(
          padding: EdgeInsets.fromLTRB(
            28,
            MediaQuery.paddingOf(context).top + 14,
            28,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Customers',
                    style: TextStyle(
                      fontSize: 28,
                      letterSpacing: -0.5,
                      fontWeight: FontWeight.w900,
                      color: VonkyColors.ink,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${rows.length}',
                    style: TextStyle(fontSize: 15, color: VonkyColors.muted),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 260,
                    child: HomeKeys(
                      onNew: scope.can('add_cloths')
                          ? () => addPiece(context)
                          : null,
                      onSearch: _searchFocus.requestFocus,
                      child: CupertinoSearchTextField(
                        controller: _search,
                        focusNode: _searchFocus,
                        placeholder: 'Search',
                        onChanged: (_) => setState(() {}),
                        style: TextStyle(
                          fontFamily: 'Satoshi',
                          fontSize: 14,
                          color: VonkyColors.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.fromLTRB(8, 14, 8, 0),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: VonkyColors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: CustomerTable(
                    rows: rows,
                    by: _by,
                    up: _up,
                    onSort: _sort,
                    prices: scope.can('amounts'),
                    onOpen: (c) => setState(() => _open = c.id),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
