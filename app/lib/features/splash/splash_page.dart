import 'package:flutter/widgets.dart';

import '../../core/brand/radii.dart';
import '../../core/widgets/skeleton.dart';
import '../home/piece_grid.dart';
import '../home/piece_tile.dart';

/// The shape of the home page in grey blocks: title, search, photo grid.
/// It lines up with the real page, so the swap is hard to see.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) => CustomScrollView(
    physics: const NeverScrollableScrollPhysics(),
    slivers: [
      SliverToBoxAdapter(
        child: SizedBox(height: MediaQuery.paddingOf(context).top + 26),
      ),
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 16, 22),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 130,
              height: 30,
              child: Skeleton(radius: Radii.small),
            ),
          ),
        ),
      ),
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SizedBox(height: 36, child: Skeleton(radius: Radii.field)),
        ),
      ),
      PieceGrid(count: 6, tile: (_, _) => const SkeletonTile()),
    ],
  );
}
