import 'package:flutter/widgets.dart';

import '../../app/scope.dart';
import '../../core/brand/colors.dart';
import 'cover.dart';
import 'face.dart';

/// The top of the You page: the Vonky cover, your photo in the middle of its
/// lower edge, your name, and one line about your work.
class ProfileHead extends StatelessWidget {
  const ProfileHead({super.key, required this.line, required this.onTap});

  /// The small line under the name, such as "2 cloths".
  final String line;
  final VoidCallback onTap;

  static const _cover = 170.0;

  @override
  Widget build(BuildContext context) {
    final prefs = AppScope.of(context).prefs;
    final top = MediaQuery.paddingOf(context).top;
    final name = prefs.name;
    return Semantics(
      button: true,
      label: 'Edit your profile',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            SizedBox(
              // Full width, or the cover shrinks to the photo's width.
              width: double.infinity,
              height: top + _cover + Face.size / 2,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: top + _cover,
                    child: const Cover(),
                  ),
                  Face(photoId: prefs.photoId, name: name),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                name.isEmpty ? 'Add your name' : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: name.isEmpty ? VonkyColors.muted : VonkyColors.ink,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              line,
              style: TextStyle(fontSize: 15, color: VonkyColors.muted),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
