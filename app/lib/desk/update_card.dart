import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';

import '../app/scope.dart';
import '../core/brand/colors.dart';
import '../data/self_update.dart';
import '../features/you/update_row.dart';
import 'hover.dart';

/// A plain sidebar row that shows when a newer version is out. Click it
/// and it updates in place, then asks you to close the app.
class UpdateCard extends StatelessWidget {
  const UpdateCard({super.key});

  @override
  Widget build(BuildContext context) {
    final updates = AppScope.of(context).session?.updates;
    if (updates == null) return const SizedBox.shrink();
    final install = updates.install;
    return ListenableBuilder(
      listenable: Listenable.merge([
        updates.available,
        install.stage,
        install.progress,
      ]),
      builder: (context, _) {
        final release = updates.available.value;
        if (release == null) return const SizedBox.shrink();
        final stage = install.stage.value;
        final working = stage == UpdateStage.working;
        final label = switch (stage) {
          UpdateStage.idle || UpdateStage.allow => 'Update available',
          UpdateStage.working =>
            'Updating ${(install.progress.value * 100).round()}%',
          UpdateStage.ready => 'Close Vonky to finish',
          UpdateStage.failed => 'Could not update. Try again',
        };
        final busy = working || stage == UpdateStage.ready;
        return Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Hover(
            onTap: busy ? null : () => startUpdate(context, release),
            child: SizedBox(
              height: 42,
              child: Stack(
                // The words sit in the middle of the row, like its neighbours.
                alignment: Alignment.centerLeft,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        HugeIcon(
                          icon: stage == UpdateStage.ready
                              ? HugeIcons.strokeRoundedCheckmarkCircle02
                              : HugeIcons.strokeRoundedDownload04,
                          size: 20,
                          strokeWidth: 1.6,
                          color: VonkyColors.ink,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: VonkyColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (working)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 2,
                      child: _bar(install.progress.value),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

Widget _bar(double done) => ClipRRect(
  borderRadius: BorderRadius.circular(2),
  child: SizedBox(
    height: 3,
    child: ColoredBox(
      color: VonkyColors.chosen,
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: done.clamp(0.02, 1),
        child: ColoredBox(color: VonkyColors.ink),
      ),
    ),
  ),
);
