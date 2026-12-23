import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/tabs.dart';
import '../../core/layout/choices.dart';
import '../../core/widgets/toast.dart';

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
  try {
    // Made smaller on the device, so it is quick to send and to show.
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 82,
      // Leaves out where the photo was taken.
      requestFullMetadata: false,
    );
    return file == null ? null : await file.readAsBytes();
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
}
