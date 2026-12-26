import 'dart:async';

import 'package:flutter/cupertino.dart';

import '../../app/scope.dart';
import '../../core/layout/wide.dart';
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
  if (install == null || !SelfUpdate.can(release)) {
    unawaited(getUpdate(context, release));
    return;
  }
  unawaited(() async {
    await install.run(release);
    // On a phone, a try that fails falls back to the download page.
    final failed = install.stage.value == UpdateStage.failed;
    if (failed && !desktop && context.mounted) {
      await getUpdate(context, release);
    }
  }());
}

/// "Update available", for the end of the settings rows. Empty when this
/// version is the newest.
List<InfoRow> updateRows(BuildContext context) {
  final updates = AppScope.of(context).session?.updates;
  final release = updates?.available.value;
  if (updates == null || release == null) return const [];
  final install = updates.install;
  final (label, value) = switch (install.stage.value) {
    UpdateStage.working => (
      'Updating',
      '${(install.progress.value * 100).round()}%',
    ),
    UpdateStage.ready => (
      desktop ? 'Close Vonky to finish' : 'Tap Install to finish',
      null,
    ),
    UpdateStage.allow => ('Allow Vonky, then tap here', null),
    _ => ('Update available', 'Version ${release.version}'),
  };
  return [
    InfoRow(
      leading: const RowIcon(CupertinoIcons.arrow_down_circle_fill),
      label: label,
      value: value,
      onTap: () => startUpdate(context, release),
    ),
  ];
}
