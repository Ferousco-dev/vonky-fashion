import 'package:flutter/cupertino.dart';

import '../../app/pull_refresh.dart';
import '../../app/scope.dart';
import '../../core/brand/colors.dart';
import '../../core/layout/wide.dart';
import '../../core/widgets/empty_state.dart';
import '../piece/piece_route.dart';
import 'add_button.dart';
import 'home_keys.dart';
import 'piece_grid.dart';
import 'piece_tile.dart';

/// Every cloth as a photo, newest first, with a search box.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _add() => addPiece(context);

  Widget _title() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 12, 12),
    child: Row(
      children: [
        Expanded(
          child: Text(
            'Cloths',
            maxLines: 1,
            style: TextStyle(
              fontSize: isWide(context) && desktop ? 28 : 34,
              fontWeight: FontWeight.w900,
              color: VonkyColors.ink,
            ),
          ),
        ),
        if (AppScope.of(context).can('add_cloths')) AddButton(onPressed: _add),
      ],
    ),
  );

  /// Nothing on this device yet: skeletons while the first sync runs,
  /// then the invitation to add a cloth.
  Widget _nothing(BuildContext context) {
    final empty = SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(top: 80),
        child: EmptyState(
          title: 'No cloths yet',
          message: 'Snap a cloth and add its sizes.',
          action: 'Add a cloth',
          onAction: _add,
        ),
      ),
    );
    final sync = AppScope.of(context).sync;
    if (sync == null) return empty;
    return ValueListenableBuilder(
      valueListenable: sync.starting,
      builder: (context, starting, _) => starting
          ? PieceGrid(count: 6, tile: (_, _) => const SkeletonTile())
          : empty,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Live(
      builder: (context, store) {
        final all = store.pieces();
        final shown = store.pieces(search: _search.text);
        return HomeKeys(
          onNew: AppScope.of(context).can('add_cloths') ? _add : null,
          onSearch: _searchFocus.requestFocus,
          child: PullRefresh(
            onRefresh: AppScope.of(context).session?.refresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(child: SizedBox(height: pad.top + 12)),
                SliverToBoxAdapter(child: _title()),
                if (all.isEmpty)
                  _nothing(context)
                else ...[
                  SliverToBoxAdapter(
                    child: SearchBox(
                      controller: _search,
                      focus: _searchFocus,
                      onChanged: () => setState(() {}),
                    ),
                  ),
                  if (shown.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text(
                          'Nothing matches that.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15.5,
                            color: VonkyColors.muted,
                          ),
                        ),
                      ),
                    )
                  else
                    PieceGrid(
                      count: shown.length,
                      idOf: (i) => shown[i].id,
                      tile: (context, i) => MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: PieceTile(
                          piece: shown[i],
                          onTap: (from) =>
                              openPiece(context, shown[i].id, from: from),
                        ),
                      ),
                    ),
                ],
                SliverToBoxAdapter(child: SizedBox(height: pad.bottom + 110)),
              ],
            ),
          ),
        );
      },
    );
  }
}
