import 'package:flutter/widgets.dart';

import '../../app/scope.dart';
import '../../core/widgets/info_group.dart';
import '../../core/widgets/sub_page.dart';
import 'version_row.dart';

/// Every saved version of a cloth's sizes, newest first. None is ever lost.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.garmentId});

  final String garmentId;

  @override
  Widget build(BuildContext context) => Live(
    builder: (context, store) {
      final versions = store.versions(garmentId);
      final byId = {for (final v in versions) v.id: v};
      return SubPage(
        title: 'History',
        children: [
          InfoGroup(
            rows: [
              for (final (i, version) in versions.indexed)
                VersionRow(
                  number: versions.length - i,
                  version: version,
                  parent: byId[version.parentId],
                  here: version.deviceId == store.ledger.deviceId,
                ),
            ],
          ),
        ],
      );
    },
  );
}
