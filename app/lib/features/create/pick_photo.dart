import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/tabs.dart';
import '../../core/layout/choices.dart';
import '../../core/widgets/toast.dart';
import '../../data/tidy_photo.dart';

/// Asks whether to take a photo or choose one, and gives back the picture,
/// made smaller. Null when nothing was picked.
Future<Uint8List?> pickPhoto(BuildContext context) async {
  // Apple's tab bar is drawn above the app, so it steps aside first.
  final desktop = !{
    TargetPlatform.iOS,
    TargetPlatform.android,
  }.contains(defaultTargetPlatform);
  // A desktop has no camera to snap with: it goes straight to a file.
  // A browser shows its own camera-or-library choice.
  final source = desktop || kIsWeb
      ? ImageSource.gallery
      : await overTabs(
          () => showChoices<ImageSource>(
            context,
            title: 'Add a photo',
            choices: const [
              (
                label: 'Take a photo',
                icon: CupertinoIcons.camera_fill,
                value: ImageSource.camera,
              ),
              (
                label: 'Choose a photo',
                icon: CupertinoIcons.photo_fill,
                value: ImageSource.gallery,
              ),
            ],
          ),
        );
  if (source == null) return null;
  // Windows and Mac hand over the photo as it is, and Android copies the
  // place it was taken into the smaller one, so there the app tidies it.
  final tidy = !kIsWeb && defaultTargetPlatform != TargetPlatform.iOS;
  final XFile? file;
  try {
    // Made smaller on the device, so it is quick to send and to show.
    file = await ImagePicker().pickImage(
      source: source,
      maxWidth: photoSide.toDouble(),
      maxHeight: photoSide.toDouble(),
      // Saved once at this quality, not twice.
      imageQuality: tidy ? null : photoQuality,
      // Leaves out where the photo was taken.
      requestFullMetadata: false,
    );
  } on PlatformException {
    if (!context.mounted) return null;
    Toast.problem(
      context,
      source == ImageSource.camera
          ? 'The camera could not open. Choose a photo instead.'
          : 'Your photos could not open. Allow them in Settings.',
    );
    return null;
  }
  if (file == null) return null;
  try {
    final bytes = await file.readAsBytes();
    return tidy ? await tidyPhoto(bytes) : bytes;
  } on Exception {
    if (context.mounted) {
      Toast.problem(context, 'That photo could not open. Try another.');
    }
    return null;
  }
}
