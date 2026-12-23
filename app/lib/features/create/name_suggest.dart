import 'package:flutter/widgets.dart';

import '../../app/scope.dart';
import '../../core/brand/colors.dart';
import '../../core/format/numbers.dart';
import '../../data/customers.dart';

/// A small list under the name box: customers whose name starts with what
/// is being typed. It is read from the device, so it keeps up with every
/// letter. When nobody matches, it is not there at all.
class NameSuggest extends StatelessWidget {
  const NameSuggest({super.key, required this.typed, required this.onPick});

  final String typed;
  final ValueChanged<Customer> onPick;

  Widget _row(Customer c, {required bool last}) => Semantics(
    button: true,
    child: MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onPick(c),
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            border: last
                ? null
                : Border(
                    bottom: BorderSide(color: VonkyColors.line, width: 0.5),
                  ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  c.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: VonkyColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                c.phone ?? plural(c.cloths, 'cloth', 'cloths'),
                maxLines: 1,
                style: TextStyle(fontSize: 13.5, color: VonkyColors.muted),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final found = AppScope.of(context).store.named(typed);
    final still = MediaQuery.disableAnimationsOf(context);
    return AnimatedSize(
      duration: Duration(milliseconds: still ? 0 : 140),
      alignment: Alignment.topCenter,
      child: found.isEmpty
          ? const SizedBox(width: double.infinity)
          : Container(
              margin: const EdgeInsets.only(top: 6),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: VonkyColors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  for (final c in found) _row(c, last: c == found.last),
                ],
              ),
            ),
    );
  }
}
