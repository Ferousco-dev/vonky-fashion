import 'package:flutter/widgets.dart';

import 'stagger.dart';

/// Photos in columns of different heights, like a pinboard: each new one
/// goes under the shortest column, so the rows never line up.
class PieceGrid extends StatelessWidget {
  const PieceGrid({
    super.key,
    required this.count,
    required this.tile,
    this.idOf,
  });

  final int count;
  final Widget Function(BuildContext context, int index) tile;

  /// The cloth's id, so its photo keeps its shape when others are added.
  final String Function(int index)? idOf;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width - 32;
    final columns = (width / 230).floor().clamp(2, 8);
    final spots = staggered(
      count: count,
      columns: columns,
      width: width,
      idOf: idOf ?? (i) => '$i',
    );
    final height = spots.fold(0.0, (h, r) => r.bottom > h ? r.bottom : h);
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      // Only the tiles on or near the screen are built, so a long list of
      // cloths does not load every photo at once.
      sliver: SliverLayoutBuilder(
        builder: (context, limits) {
          final from = limits.scrollOffset + limits.cacheOrigin;
          final to = from + limits.remainingCacheExtent;
          return SliverToBoxAdapter(
            child: SizedBox(
              height: height,
              child: Stack(
                children: [
                  for (var i = 0; i < count; i++)
                    if (spots[i].bottom >= from && spots[i].top <= to)
                      Positioned.fromRect(
                        key: ValueKey(idOf?.call(i) ?? i),
                        rect: spots[i],
                        child: tile(context, i),
                      ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
