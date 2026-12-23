import 'dart:async';

import 'package:flutter/cupertino.dart';

import '../../app/scope.dart';
import '../../core/platform/paper_out.dart';
import '../../core/widgets/info_group.dart';
import '../../core/widgets/plain_toast.dart';
import '../../core/widgets/row_icon.dart';
import '../../data/self_update.dart';
import '../../data/updates.dart';

/// Opens the page or package for a newer version.
Future<void> getUpdate(BuildContext context, Release release) async {
  if (await PaperOut.open(release.url) || !context.mounted) return;
  showPlainToast(context, 'Could not open the update.');
}

/// Updates inside the app where the device can; otherwise opens the page.
void startUpdate(BuildContext context, Release release) {
  final install = AppScope.of(context).session?.updates.install;
  if (install != null && SelfUpdate.can(release)) {
    unawaited(install.run(release));
  } else {
    unawaited(getUpdate(context, release));
  }
}

/// "Update available", for the end of the settings rows. Empty when this
/// version is the newest.
List<InfoRow> updateRows(BuildContext context) {
  final release = AppScope.of(context).session?.updates.available.value;
  if (release == null) return const [];
  return [
    InfoRow(
      leading: const RowIcon(CupertinoIcons.arrow_down_circle_fill),
      label: 'Update available',
      value: 'Version ${release.version}',
      onTap: () => startUpdate(context, release),
    ),
  ];
}
