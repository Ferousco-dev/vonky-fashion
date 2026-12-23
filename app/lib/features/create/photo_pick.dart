import '../../core/brand/radii.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../core/brand/colors.dart';
import 'pick_photo.dart';

/// The cloth's photo on the new-cloth sheet. A cloth cannot be saved
/// without one. Tap to take a photo or choose one.
class PhotoPick extends StatelessWidget {
  const PhotoPick({super.key, required this.photo, required this.onPicked});

  final Uint8List? photo;
  final ValueChanged<Uint8List> onPicked;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: photo == null ? 'Add a photo of the cloth' : 'Change the photo',
    excludeSemantics: true,
    child: GestureDetector(
      onTap: () async {
        final bytes = await pickPhoto(context);
        if (bytes != null) onPicked(bytes);
      },
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Radii.card),
          child: photo != null
              ? Image.memory(photo!, fit: BoxFit.cover, gaplessPlayback: true)
              : ColoredBox(
                  color: VonkyColors.white,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        CupertinoIcons.camera,
                        size: 30,
                        color: VonkyColors.ink,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Add a photo of the cloth',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: VonkyColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    ),
  );
}
