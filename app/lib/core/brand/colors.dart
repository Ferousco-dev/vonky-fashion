import 'package:flutter/painting.dart';

/// Brand colours. Vonky is black on white, and white on black when dark.
/// This is the only file that sets colours. Each one has a light and a
/// dark value; `ink` is always the colour of text, `white` of cards.
abstract final class VonkyColors {
  /// True while the app is drawn dark. Only the theme sets this.
  static bool dark = false;

  static Color _pick(int light, int night) => Color(dark ? night : light);

  /// Text, and the fill of the main buttons.
  static Color get ink => _pick(0xFF111111, 0xFFF5F5F7);

  /// Cards and fields, and what is drawn on top of `ink`.
  static Color get white => _pick(0xFFFFFFFF, 0xFF1E1E21);
  static Color get soft => _pick(0xFFF4F2F0, 0xFF2A2A2E);
  static Color get muted => _pick(0xFF6B6B6B, 0xFF9C9CA3);

  /// Grouped page background (iOS system grouped grey).
  static Color get group => _pick(0xFFF2F2F7, 0xFF101012);

  /// Hint text inside empty fields.
  static Color get hint => _pick(0xFFA9A39E, 0xFF6E6E75);

  /// Thin lines between rows and panes.
  static Color get line => _pick(0x22000000, 0x2EFFFFFF);

  /// Errors and things that cannot be undone.
  static Color get danger => _pick(0xFFE5484D, 0xFFFF6369);

  /// Saved to the cloud.
  static Color get success => _pick(0xFF1F9D55, 0xFF3DD68C);

  /// A block standing in for something still loading, and its sheen.
  static Color get skeleton => _pick(0xFFE6E5EA, 0xFF26262A);
  static Color get sheen => _pick(0xFFF6F6F9, 0xFF34343A);

  /// Dims the page behind a sheet.
  static Color get scrim => _pick(0x59000000, 0x99000000);

  /// Behind a photo opened full screen, and behind a page that stepped back.
  static const backdrop = Color(0xFF000000);

  /// Waiting to be sent.
  static Color get waiting => _pick(0xFFB54303, 0xFFF0883E);

  /// Always light, for text and icons drawn over a photo.
  static const onPhoto = Color(0xFFFFFFFF);

  /// A printed receipt. Paper stays white with dark print, light or dark.
  static const paper = Color(0xFFFFFFFF);
  static const paperInk = Color(0xFF111111);
  static const paperShadow = Color(0x26000000);

  /// Desktop, after Lumo: the window behind the page, the ledge under a
  /// raised row or card, and the tint under the pointer.
  static Color get desk => _pick(0xFFE7E7EC, 0xFF09090A);
  static Color get ledge => _pick(0xFFD9D9E0, 0xFF000000);
  static Color get hover => _pick(0x0A000000, 0x0FFFFFFF);
  static Color get chosen => _pick(0x12000000, 0x1FFFFFFF);
  static Color get panelShadow => _pick(0x1F000000, 0x66000000);

  /// A face with no photo, after Apple's Contacts: grey, lighter on top.
  static const faceTop = Color(0xFFA6AAB4);
  static const faceBottom = Color(0xFF6C6F78);
  static const faceInk = Color(0xFFFFFFFF);

  /// The ink of the rubber stamp on a receipt.
  static const stampInk = Color(0xD9B3261E);
}
